import 'dart:convert';

class MembershipDeferred implements Exception {
  const MembershipDeferred(this.saved);
  final bool saved;
  @override
  String toString() => saved
      ? '保存済みです。入力を変えずにもう一度操作すると反映状況を確認できます。'
      : '保存結果が未確認です。同じ内容で再確認してください。';
}

typedef ManagementSave = Future<Map<String, dynamic>> Function(
  String name,
  String id,
  Map<String, dynamic> changes,
  int? version,
);
typedef ManagementCall = Future<dynamic> Function(
  String name,
  Map<String, dynamic> data,
);

class OperationMissing implements Exception {
  const OperationMissing();
}

class SaveRejected implements Exception {
  const SaveRejected(this.message);
  final String message;
  @override
  String toString() => message;
}

class MembershipOperation {
  MembershipOperation(
    this.name,
    this.input, {
    this.uid,
    required this.call,
    required this.refresh,
  });
  final String? uid;
  final String name;
  // 作成時に採番する対象IDは、同じ入力を再試行するたびに変わる。
  String get requestKey {
    final creates =
        name == 'createGroup' ||
        name == 'registerMember' ||
        (name == 'saveMember' && input['expectedVersion'] == null);
    return jsonEncode([
      uid,
      name,
      if (!creates) input['targetId'],
      input['expectedVersion'],
      input['changes'],
    ]);
  }

  final Map<String, dynamic> input;
  final ManagementCall call;
  final Future<Set<String>> Function() refresh;
  bool saved = false;
  bool _sent = false;
  int _attempt = 0;
  void stopWaiting() {
    _attempt++;
  }

  Future<Map<String, dynamic>?> check() async {
    final attempt = ++_attempt;
    dynamic response;
    if (!_sent) {
      _sent = true;
      try {
        response = await call(name, input);
      } on SaveRejected {
        rethrow;
      } catch (_) {
        // 応答が失われた場合も、保存の有無を先に確認する。
      }
    }
    if (attempt != _attempt) return null;
    if (response == null) {
      try {
        response = await call('getMembershipOperation', {
          'operationId': input['operationId'],
        });
      } on OperationMissing {
        if (saved || attempt != _attempt) return null;
        response = await call(name, input);
      }
    }
    if (attempt != _attempt) return null;
    saved = true;
    final result = Map<String, dynamic>.from(response as Map);
    if (result['status'] != 'completed') return null;
    final ids = result['groupIds'] as List?;
    if (ids != null) {
      final expected = ids.cast<String>().toSet();
      final actual = await refresh();
      if (actual.length != expected.length || !actual.containsAll(expected)) {
        return null;
      }
    }
    return result;
  }
}
