import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memora/application/models/app_mode.dart';
import 'package:memora/application/services/android_widget_cache_storage.dart';
import 'package:memora/application/services/android_widget_update_interval_storage.dart';
import 'package:memora/application/services/combined_android_widget_launch_uri_source.dart';
import 'package:memora/application/usecases/android_widget/refresh_android_widget_caches_usecase.dart';
import 'package:memora/application/usecases/android_widget/update_android_widget_interval_usecase.dart';
import 'package:memora/application/usecases/android_widget/watch_android_widget_launch_uri_usecase.dart';
import 'package:memora/composition_root/providers/background_task_providers.dart';
import 'package:memora/composition_root/providers/calendar_notification_providers.dart';
import 'package:memora/composition_root/providers/calendar_widget_providers.dart';
import 'package:memora/composition_root/providers/offline_backup_operation_lock_provider.dart';
import 'package:memora/infrastructure/config/resolved_app_mode_provider.dart';
import 'package:memora/infrastructure/services/home_widget_android_widget_launch_uri_source.dart';
import 'package:memora/infrastructure/services/home_widget_installed_kinds.dart';

final androidWidgetCacheStorageProvider = Provider<AndroidWidgetCacheStorage>((
  ref,
) {
  throw UnimplementedError('AndroidWidgetCacheStorageが注入されていません');
});

final androidWidgetUpdateIntervalStorageProvider =
    Provider<AndroidWidgetUpdateIntervalStorage>((ref) {
      throw UnimplementedError('AndroidWidgetUpdateIntervalStorageが注入されていません');
    });

final androidWidgetPeriodicUpdateRegistrarProvider =
    Provider<RegisterAndroidWidgetPeriodicUpdateTask>((ref) {
      final registration = ref.watch(startupBackgroundRegistrationProvider);
      return (_) => registration.registerWidget();
    });

final updateAndroidWidgetIntervalUsecaseProvider =
    Provider<UpdateAndroidWidgetIntervalUsecase>((ref) {
      return UpdateAndroidWidgetIntervalUsecase(
        storage: ref.watch(androidWidgetUpdateIntervalStorageProvider),
        registerPeriodicUpdateTask: ref.watch(
          androidWidgetPeriodicUpdateRegistrarProvider,
        ),
        operationLock: ref.watch(appModeProvider) == AppMode.offline
            ? ref.watch(offlineBackupRestoreOperationLockProvider)
            : null,
      );
    });

final watchAndroidWidgetLaunchUriUsecaseProvider =
    Provider<WatchAndroidWidgetLaunchUriUsecase>((ref) {
      return WatchAndroidWidgetLaunchUriUsecase(
        CombinedAndroidWidgetLaunchUriSource([
          const HomeWidgetAndroidWidgetLaunchUriSource(),
          ref.watch(localCalendarNotificationGatewayProvider),
        ]),
      );
    });

final loadInstalledAndroidWidgetKindsProvider =
    Provider<Future<Set<AndroidWidgetKind>> Function()>(
      (ref) => loadInstalledAndroidWidgetKinds,
    );

final refreshSelectedAndroidWidgetCacheProvider =
    Provider<Future<void> Function()>((ref) {
      return () =>
          ref.read(refreshAndroidWidgetCachesUsecaseProvider).execute();
    });

final refreshSelectedCalendarWidgetCacheProvider =
    Provider<Future<void> Function({bool force})>((ref) {
      return ({force = true}) {
        if (!force) {
          return ref.read(refreshCalendarWidgetProvider)(
            null,
            afterMutation: true,
          );
        }
        return ref
            .read(refreshAndroidWidgetCachesUsecaseProvider)
            .execute(kinds: const {AndroidWidgetKind.calendar});
      };
    });

final refreshAndroidWidgetCachesUsecaseProvider =
    Provider<RefreshAndroidWidgetCachesUsecase>(
      (ref) => RefreshAndroidWidgetCachesUsecase(
        loadInstalledKinds: ref.watch(loadInstalledAndroidWidgetKindsProvider),
        refreshCalendar: () => ref.read(refreshCalendarWidgetProvider)(
          null,
          force: true,
          afterMutation: true,
        ),
      ),
    );
