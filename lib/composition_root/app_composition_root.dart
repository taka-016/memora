import 'package:memora/composition_root/providers/membership_providers.dart';
import 'package:memora/presentation/notifiers/app_availability/app_availability_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:memora/application/services/app_services.dart';
import 'package:memora/composition_root/providers/app_providers.dart';
import 'package:memora/composition_root/providers/android_widget_providers.dart';
import 'package:memora/core/app_logger.dart';
import 'package:memora/infrastructure/factories/app_services_factory.dart';
import 'package:memora/infrastructure/services/home_widget_android_widget_cache_storage.dart';
import 'package:memora/infrastructure/services/shared_preferences_android_widget_update_interval_storage.dart';

class AppCompositionRoot {
  AppCompositionRoot() : services = AppServicesFactory.create();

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
    ...firebaseMembershipOverrides,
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
