import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Androidウィジェットからのアプリ起動', () {
    test('ウィジェットの起動URIをFlutterの自動リンク処理で重複処理しない', () {
      final manifest = File('android/app/src/main/AndroidManifest.xml')
          .readAsStringSync();
      expect(
        manifest,
        matches(
          RegExp(
            r'android:name="flutter_deeplinking_enabled"\s+android:value="false"',
          ),
        ),
      );
    });
  });
}
