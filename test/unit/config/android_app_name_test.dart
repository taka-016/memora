import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Androidのアプリと各ウィジェットの表示名はビルド種別と配色ごとに分かれる', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    final commonStrings = File('android/app/src/main/res/values/strings.xml')
        .readAsStringSync();
    final debugStrings = File('android/app/src/debug/res/values/strings.xml')
        .readAsStringSync();
    expect(manifest, contains('android:label="@string/app_name"'));
    expect(commonStrings, contains('<string name="app_name">memora</string>'));
    expect(
      debugStrings,
      contains('<string name="app_name">memora-debug</string>'),
    );
    const variants = {
      'CalendarWidgetReceiver': ('calendar_widget_name', 'カレンダー（ライト）'),
      'CalendarDarkWidgetReceiver': ('calendar_widget_dark_name', 'カレンダー（ダーク）'),
    };
    final receivers = RegExp(r'<receiver\b[^>]*>')
        .allMatches(manifest)
        .map((match) => match.group(0)!);
    for (final entry in variants.entries) {
      final (resourceName, label) = entry.value;
      final declaration = receivers.singleWhere(
        (receiver) => receiver.contains('android:name=".${entry.key}"'),
      );
      expect(declaration, contains('android:label="@string/$resourceName"'));
      expect(
        commonStrings,
        contains('<string name="$resourceName">memora $label</string>'),
      );
    }
  });
}
