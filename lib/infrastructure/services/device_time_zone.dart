import 'package:flutter/services.dart';
import 'package:memora/infrastructure/services/iana_calendar_time_zone.dart';
import 'package:memora/domain/exceptions/validation_exception.dart';

Future<String?> readDeviceTimeZone() async {
  const channel = MethodChannel('memora/device_time_zone');
  try {
    final id = await channel.invokeMethod<String>('current');
    if (id == null) return null;
    calendarZone.local(DateTime.utc(2000), id);
    return id;
  } on MissingPluginException {
    return null;
  } on PlatformException {
    return null;
  } on ValidationException {
    return null;
  }
}
