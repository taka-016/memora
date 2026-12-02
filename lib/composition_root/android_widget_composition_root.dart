import 'package:memora/composition_root/providers/app_availability_providers.dart';
import 'package:memora/application/usecases/android_widget/refresh_android_widget_caches_usecase.dart';

import 'package:memora/composition_root/providers/calendar_widget_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memora/application/models/app_mode.dart';
import 'package:memora/application/services/offline_backup_restore_operation_lock.dart';
import 'package:memora/composition_root/providers/offline_database_provider.dart';
import 'package:memora/composition_root/providers/offline_backup_operation_lock_provider.dart';
import 'package:memora/composition_root/providers/offline_backup_providers.dart';
import 'package:memora/infrastructure/database/offline_database.dart';
import 'package:memora/application/services/app_mode_resolver.dart';
import 'package:memora/infrastructure/config/app_mode_build_configuration.dart';
import 'package:memora/application/usecases/android_widget/android_widget_action_handler.dart';
import 'package:memora/composition_root/app_composition_root.dart';
import 'package:memora/composition_root/providers/android_widget_providers.dart';
import 'package:memora/infrastructure/backup/offline_backup_restore_recovery.dart';
import 'package:memora/infrastructure/services/method_channel_android_widget_toast_notifier.dart';

Future<void> withAndroidWidgetDependencies(
  Future<void> Function(
    AndroidWidgetActionHandler handler,
    RefreshAndroidWidgetCachesUsecase caches,
  )
  action, {
  OfflineDatabase Function()? createOfflineDatabase,
  Future<void> Function(OfflineDatabase database)? recoverPendingRestore,
  Future<void> Function(ProviderContainer container)? retryPendingRestore,
  OfflineBackupRestoreOperationLock? operationLock,
}) async {
  final mode = const AppModeResolver().resolve(
    forcedMode: AppModeBuildConfiguration.fromEnvironment().forcedMode,
  );
  final root = AppCompositionRoot(mode);
  final database = mode == AppMode.offline
      ? (createOfflineDatabase ?? OfflineDatabase.device)()
      : null;
  ProviderContainer? container;
  try {
    await database?.initialize();
    if (database != null) {
      await (recoverPendingRestore ??
          (database) =>
              recoverPendingOfflineBackupRestore(database: database))(database);
    }
    await root.initialize();
    container = ProviderContainer(
      overrides: [
        ...root.overrides,
        if (database != null)
          offlineDatabaseProvider.overrideWithValue(database),
      ],
    );
    if (database != null) {
      try {
        await (retryPendingRestore ??
            (container) => container
                .read(retryPendingOfflineBackupRestoreUsecaseProvider)
                .execute())(container);
      } catch (error, stackTrace) {
        root.services.log.w(
          '復元後の派生データ同期を次回のウィジェット起動時に再試行します',
          error: error,
          stackTrace: stackTrace,
        );
      }
    }
    final handler = AndroidWidgetActionHandler(
      showToast: const MethodChannelAndroidWidgetToastNotifier().show,
      refreshCalendar: (date, {force = false}) =>
          container!.read(refreshCalendarWidgetProvider)(date, force: force),
    );
    final caches = RefreshAndroidWidgetCachesUsecase(
      loadInstalledKinds: container.read(
        loadInstalledAndroidWidgetKindsProvider,
      ),
      refreshCalendar: () => container!.read(refreshCalendarWidgetProvider)(
        null,
        force: true,
        moveToToday: true,
      ),
    );
    if (database == null) {
      await container
          .read(checkAppAvailabilityUsecaseProvider)
          .runIfAvailable(() => action(handler, caches));
    } else {
      final OfflineBackupRestoreOperationLock activeOperationLock =
          operationLock ??
          container.read(offlineBackupRestoreOperationLockProvider);
      await activeOperationLock.run(() => action(handler, caches));
    }
  } finally {
    container?.dispose();
    await database?.close();
  }
}
