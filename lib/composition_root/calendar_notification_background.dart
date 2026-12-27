import 'package:memora/composition_root/providers/app_availability_providers.dart';

import 'dart:io';

import 'package:workmanager/workmanager.dart';
import 'package:memora/application/services/calendar/calendar_notification_gateway.dart';
import 'package:memora/composition_root/app_composition_root.dart';
import 'package:memora/composition_root/providers/calendar_notification_providers.dart';

const calendarNotificationPeriodicTaskName =
    'memora_calendar_notification_refresh';

Future<void> registerCalendarNotificationBackgroundUpdate() async {
  if (!Platform.isAndroid) return;
  await Workmanager().registerPeriodicTask(
    calendarNotificationPeriodicTaskName,
    calendarNotificationPeriodicTaskName,
    existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
    frequency: const Duration(hours: 1),
    constraints: Constraints(networkType: NetworkType.connected),
  );
}

Future<bool> refreshCalendarNotificationsInBackground() async {
  try {
    return await _refreshCalendarNotificationsInBackground();
  } catch (_) {
    return false;
  }
}

Future<bool> _refreshCalendarNotificationsInBackground() async {
  final root = AppCompositionRoot();
  await root.initialize();
  final container = root.createContainer();
  try {
    Future<bool> synchronize() async =>
        await container
            .read(synchronizeCalendarNotificationsUsecaseProvider)
            .execute() !=
        CalendarNotificationStatus.failed;
    var succeeded = true;
    await container.read(checkAppAvailabilityUsecaseProvider).runIfAvailable(
      () async {
        succeeded = await synchronize();
      },
    );
    return succeeded;
  } finally {
    container.dispose();
  }
}
