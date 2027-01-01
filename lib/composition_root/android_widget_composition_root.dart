import 'package:memora/composition_root/providers/app_availability_providers.dart';
import 'package:memora/application/usecases/android_widget/refresh_android_widget_caches_usecase.dart';

import 'package:memora/composition_root/providers/calendar_widget_providers.dart';
import 'package:memora/application/usecases/android_widget/android_widget_action_handler.dart';
import 'package:memora/composition_root/app_composition_root.dart';
import 'package:memora/composition_root/providers/android_widget_providers.dart';
import 'package:memora/infrastructure/services/method_channel_android_widget_toast_notifier.dart';

Future<void> withAndroidWidgetDependencies(
  Future<void> Function(
    AndroidWidgetActionHandler handler,
    RefreshAndroidWidgetCachesUsecase caches,
  )
  action,
) async {
  final root = AppCompositionRoot();
  await root.initialize();
  final container = root.createContainer();
  try {
    final handler = AndroidWidgetActionHandler(
      showToast: const MethodChannelAndroidWidgetToastNotifier().show,
      refreshCalendar: (date, {force = false}) =>
          container.read(refreshCalendarWidgetProvider)(date, force: force),
    );
    final caches = RefreshAndroidWidgetCachesUsecase(
      loadInstalledKinds: container.read(
        loadInstalledAndroidWidgetKindsProvider,
      ),
      refreshCalendar: () => container.read(refreshCalendarWidgetProvider)(
        null,
        force: true,
        refreshToday: true,
      ),
    );
    await container
        .read(checkAppAvailabilityUsecaseProvider)
        .runIfAvailable(() => action(handler, caches));
  } finally {
    container.dispose();
  }
}
