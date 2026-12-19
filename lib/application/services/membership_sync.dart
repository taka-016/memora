class MembershipSync {
  MembershipSync({
    required this.refresh,
    required this.registration,
    this.interval = const Duration(seconds: 2),
    this.timeout = const Duration(seconds: 30),
  });
  final Future<Map<String, dynamic>> Function() refresh;
  final Future<(String, Set<String>)> Function() registration;
  final Duration interval;
  final Duration timeout;

  Future<bool> waitForRegistration() {
    (String, Set<String>)? expected;
    return _wait(() async {
      final claims = await refresh();
      final (member, groups) = expected ??= await registration();
      final ids = _groups(member, claims);
      return ids != null &&
          ids.length == groups.length &&
          ids.containsAll(groups);
    });
  }

  Future<bool> waitForGroup(
    String memberId,
    String groupId, {
    required bool joined,
  }) => _wait(
    () async =>
        (_groups(memberId, await refresh()))?.contains(groupId) == joined,
  );

  Set<String>? _groups(String memberId, Map<String, dynamic> claims) {
    final groups = claims['groupIds'];
    if (claims['memberId'] != memberId ||
        groups is! List ||
        groups.any((id) => id is! String)) {
      return null;
    }
    return groups.cast<String>().toSet();
  }

  Future<bool> _wait(Future<bool> Function() matches) async {
    final watch = Stopwatch()..start();
    while (watch.elapsed < timeout) {
      try {
        if (await matches().timeout(timeout - watch.elapsed)) return true;
      } catch (_) {
        // 保存は完了しているため、通信失敗時も権限の確認だけを再試行する。
      }
      final remaining = timeout - watch.elapsed;
      if (remaining > Duration.zero) {
        await Future<void>.delayed(remaining < interval ? remaining : interval);
      }
    }
    return false;
  }
}
