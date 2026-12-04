import 'package:memora/application/dtos/android_widget/android_widget_update_interval.dart';
import 'package:memora/application/models/offline_backup_snapshot.dart';

class SynchronizeOfflineBackupRestoreUsecase {
  const SynchronizeOfflineBackupRestoreUsecase({
    required this.registerPeriodicUpdateTask,
    required this.refreshCalendarCache,
  });

  final Future<void> Function() refreshCalendarCache;
  final Future<void> Function(Duration frequency) registerPeriodicUpdateTask;

  Future<void> execute(
    OfflineBackupSnapshot snapshot, {
    bool registerPeriodicTask = true,
  }) async {
    final interval = AndroidWidgetUpdateInterval.values
        .where(
          (value) =>
              value.duration.inMinutes ==
              snapshot.settings.androidWidgetUpdateIntervalMinutes,
        )
        .firstOrNull;
    if (interval == null) {
      throw const FormatException('バックアップのウィジェット更新間隔が不正です。');
    }

    Object? cacheError;
    StackTrace? cacheStackTrace;
    try {
      await refreshCalendarCache();
    } catch (error, stackTrace) {
      cacheError ??= error;
      cacheStackTrace ??= stackTrace;
    }
    try {
      if (registerPeriodicTask) {
        await registerPeriodicUpdateTask(interval.duration);
      }
    } catch (error, stackTrace) {
      if (cacheError == null) Error.throwWithStackTrace(error, stackTrace);
    }
    if (cacheError != null) {
      Error.throwWithStackTrace(cacheError, cacheStackTrace!);
    }
  }
}
