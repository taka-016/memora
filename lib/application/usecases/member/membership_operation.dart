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
    required this.call,
    required this.refresh,
  });
  final String name;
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
