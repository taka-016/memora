import 'dart:async';

import 'package:memora/application/usecases/member/membership_operation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'membership_notifier.g.dart';

enum MembershipState { idle, saving, failed, unknown, pending, completed }

@Riverpod(keepAlive: true)
class MembershipNotifier extends _$MembershipNotifier {
  Completer<bool>? _decision;
  final _deferred = <String, MembershipOperation>{};
  bool _busy = false;
  @override
  MembershipState build() {
    ref.onDispose(() => _decision?.complete(false));
    return MembershipState.idle;
  }

  void retry() => _decide(true);
  void close() => _decide(false);
  void _decide(bool retry) {
    final decision = _decision;
    _decision = null;
    decision?.complete(retry);
  }

  Future<Map<String, dynamic>> run(MembershipOperation operation) async {
    if (_busy) throw const SaveRejected('前の操作を確認中です');
    _busy = true;
    _deferred.removeWhere((_, pending) => pending.uid != operation.uid);
    final key = operation.requestKey;
    operation = _deferred.remove(key) ?? operation;
    try {
      while (ref.mounted) {
        state = MembershipState.saving;
        final timer = Stopwatch()..start();
        const limit = Duration(seconds: 30);
        while (timer.elapsed < limit) {
          try {
            final result = await operation.check().timeout(
              limit - timer.elapsed,
            );
            if (!ref.mounted) break;
            if (result != null) {
              state = MembershipState.completed;
              return result;
            }
          } on SaveRejected {
            if (!operation.saved) {
              if (ref.mounted) state = MembershipState.failed;
              rethrow;
            }
            break;
          } catch (_) {
            operation.stopWaiting();
            break;
          }
          if (timer.elapsed + const Duration(seconds: 1) >= limit) break;
          await Future<void>.delayed(const Duration(seconds: 1));
          if (!ref.mounted) break;
        }
        if (!ref.mounted) break;
        final decision = _decision = Completer<bool>();
        state = operation.saved
            ? MembershipState.pending
            : MembershipState.unknown;
        if (!await decision.future) break;
      }
      if (ref.mounted) _deferred[key] = operation;
      throw MembershipDeferred(operation.saved);
    } finally {
      _busy = false;
      if (ref.mounted &&
          state != MembershipState.failed &&
          state != MembershipState.completed) {
        state = MembershipState.idle;
      }
    }
  }
}
