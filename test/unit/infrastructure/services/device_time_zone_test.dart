import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memora/infrastructure/services/device_time_zone.dart';
import 'package:memora/infrastructure/services/iana_calendar_time_zone.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('memora/device_time_zone');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  for (final (zone, minutes) in [
    ('UTC', 0),
    ('Asia/Calcutta', 330),
    ('Europe/Kiev', 120),
    ('GMT+05:30', 330),
  ]) {
    test('端末の地域 $zone を取得し現地時刻で保存・表示できる', () async {
      messenger.setMockMethodCallHandler(channel, (call) async => zone);
      final id = await readDeviceTimeZone();
      expect(id, zone);
      final instant = DateTime.utc(2026, 1, 1);
      final wall = instant.add(Duration(minutes: minutes));
      expect(calendarZone.local(instant, zone), wall);
      expect(calendarZone.resolve(wall, zone), instant);
    });
  }
}
