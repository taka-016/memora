import 'package:flutter/services.dart';
import 'package:memora/infrastructure/services/iana_calendar_time_zone.dart';

Future<String?> readDeviceTimeZone() async {
  const channel = MethodChannel('memora/device_time_zone');
  try {
    final id = await channel.invokeMethod<String>('current');
    return id != null && calendarZone.supports(id) ? id : null;
  } on MissingPluginException {
    return null;
  } on PlatformException {
    return null;
  }
}
