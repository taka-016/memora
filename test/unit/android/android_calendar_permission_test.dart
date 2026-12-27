import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('端末カレンダーは読み取り権限を要求する', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    expect(manifest, contains('android.permission.READ_CALENDAR'));
    expect(manifest, isNot(contains('android.permission.WRITE_CALENDAR')));
  });
}
