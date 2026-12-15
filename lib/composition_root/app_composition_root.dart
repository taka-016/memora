import 'package:memora/infrastructure/services/membership_claims.dart';
import 'package:memora/composition_root/providers/startup_common_data_providers.dart';
import 'package:memora/presentation/notifiers/app_availability/app_availability_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:memora/application/models/app_mode.dart';
import 'package:memora/application/services/app_mode_resolver.dart';
import 'package:memora/application/services/app_services.dart';
import 'package:memora/composition_root/providers/app_providers.dart';
import 'package:memora/composition_root/providers/android_widget_providers.dart';
import 'package:memora/core/app_logger.dart';
import 'package:memora/infrastructure/backup/offline_backup_restore_recovery.dart';
import 'package:memora/infrastructure/config/app_mode_build_configuration.dart';
import 'package:memora/infrastructure/config/resolved_app_mode_provider.dart';
import 'package:memora/infrastructure/factories/app_services_factory.dart';
import 'package:memora/infrastructure/services/home_widget_android_widget_cache_storage.dart';
import 'package:memora/infrastructure/services/shared_preferences_android_widget_update_interval_storage.dart';

class AppCompositionRoot {
  AppCompositionRoot(
    this.mode, {
    this.requestedValue,
    Future<void> Function()? recoverPendingRestore,
  }) : services = AppServicesFactory.create(
         mode,
         recoverPendingRestore: recoverPendingRestore,
       );

  factory AppCompositionRoot.fromBuildConfiguration() {
    final configuration = AppModeBuildConfiguration.fromEnvironment();
    final mode = const AppModeResolver().resolve(
      forcedMode: configuration.forcedMode,
    );
    return AppCompositionRoot(
      mode,
      requestedValue: configuration.requestedValue,
      recoverPendingRestore: mode == AppMode.offline
          ? () => recoverPendingOfflineBackupRestore()
          : null,
    );
  }

  final AppMode mode;
  final String? requestedValue;
  final AppServices services;

  Future<void> initialize({ProviderContainer? availabilityContainer}) async {
    logger = services.log;
    await Future.wait([
      () async {
        await services.initialize();
        availabilityContainer?.read(appAvailabilityNotifierProvider);
      }(),
      _synchronizeClock(),
    ]);
    logger = services.log;
  }

  Future<void> _synchronizeClock() async {
    try {
      await services.clock.sync();
    } catch (error, stackTrace) {
      services.log.w('時刻の同期に失敗しました', error: error, stackTrace: stackTrace);
    }
  }

  List<Override> get overrides => [
    appModeProvider.overrideWithValue(mode),
    if (mode == AppMode.online) ...[
      cachedMembershipProvider.overrideWithValue(currentGroupIds),
      refreshMembershipProvider.overrideWithValue(() async {
        await currentGroupIds(force: true);
      }),
    ],
    appClockProvider.overrideWithValue(services.clock),
    androidWidgetCacheStorageProvider.overrideWithValue(
      const HomeWidgetAndroidWidgetCacheStorage(),
    ),
    androidWidgetUpdateIntervalStorageProvider.overrideWithValue(
      const SharedPreferencesAndroidWidgetUpdateIntervalStorage(),
    ),
  ];

  ProviderContainer createContainer() =>
      ProviderContainer(overrides: overrides);
}
