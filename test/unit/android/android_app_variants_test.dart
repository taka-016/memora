import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _buildGradlePath = 'android/app/build.gradle.kts';

void main() {
  group('Androidアプリバリアント', () {
    late String buildGradle;

    setUpAll(() {
      buildGradle = File(_buildGradlePath).readAsStringSync();
    });

    test('デバッグ版だけにdebugサフィックスを付けリリース版と併存できる', () {
      expect(
        buildGradle,
        matches(
          RegExp(
            r'getByName\("debug"\)\s*\{\s*applicationIdSuffix = "\.debug"',
          ),
        ),
      );
      final release = RegExp(r'getByName\("release"\)\s*\{([^}]+)\}')
          .firstMatch(buildGradle)!;
      expect(release.group(1), isNot(contains('applicationIdSuffix')));
    });

    test('アプリにFirebase設定を適用する', () {
      expect(buildGradle, contains('id("com.google.gms.google-services")'));
      expect(
        buildGradle,
        contains('applicationId = "io.github.taka016.memora"'),
      );
    });
  });
}
