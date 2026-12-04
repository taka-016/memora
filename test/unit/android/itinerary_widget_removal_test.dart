import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Androidのウィジェット登録から旧旅程ウィジェットを除外する', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    expect(manifest, isNot(contains('.ItineraryWidgetReceiver')));
    expect(manifest, isNot(contains('.ItineraryDarkWidgetReceiver')));
    expect(manifest, isNot(contains('.ItineraryWidgetListService')));
    for (final name in [
      'CalendarWidgetReceiver',
      'CalendarDarkWidgetReceiver',
      'DailyCalendarWidgetReceiver',
      'DailyCalendarDarkWidgetReceiver',
    ]) {
      expect(manifest, contains('.$name'));
    }
  });
}
