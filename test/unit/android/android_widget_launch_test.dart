import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _mainPath = 'lib/main.dart';
const _topPagePath = 'lib/presentation/app/top_page.dart';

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

    test('Flutter起動時にウィジェット起動Notifierを初期化する', () {
      final source = File(_mainPath).readAsStringSync();

      expect(source, contains('androidWidgetLaunchNotifierProvider'));
      expect(
        source,
        contains('ref.watch(androidWidgetLaunchNotifierProvider)'),
      );
    });

    test('TopPageはNotifierが解決した遷移要求だけを処理する', () {
      final source = File(_topPagePath).readAsStringSync();

      expect(source, isNot(contains('get_trip_entry_by_id_usecase.dart')));
      expect(source, isNot(contains('get_groups_with_members_usecase.dart')));
      expect(source, contains('resolvePendingLaunch'));
      expect(source, contains('takeResolution'));
    });
  });
}
