import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('カレンダーは標準の4行ホーム画面でも追加できるサイズを指定する', () {
    final calendar = File(
      'android/app/src/main/res/xml/calendar_widget_info.xml',
    ).readAsStringSync();
    expect(calendar, contains('android:targetCellHeight="4"'));
    expect(calendar, contains('android:minHeight="280dp"'));
    expect(calendar, contains('android:minResizeHeight="280dp"'));
  });
}
