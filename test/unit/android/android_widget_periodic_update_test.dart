import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _pubspecPath = 'pubspec.yaml';
const _backgroundUpdatePath =
    'lib/composition_root/android_widget_background_update.dart';
const _mainPath = 'lib/composition_root/app_bootstrap.dart';
const _fallbackSchedulerPath =
    'android/app/src/main/kotlin/io/github/taka016/memora/AndroidWidgetUpdateFallbackScheduler.kt';
const _fallbackReceiverPath =
    'android/app/src/main/kotlin/io/github/taka016/memora/AndroidWidgetUpdateFallbackReceiver.kt';
const _widgetInfoPath = 'android/app/src/main/res/xml/calendar_widget_info.xml';
const _androidManifestPath = 'android/app/src/main/AndroidManifest.xml';
const _buildGradlePath = 'android/app/build.gradle.kts';

void main() {
  group('AndroidWidgetPeriodicUpdate', () {
    test('カレンダーの利用者があれば定期更新を回復する', () {
      final source = File(_fallbackSchedulerPath).readAsStringSync();
      expect(source, contains('memora_widget_calendar_scope'));
      expect(source, contains('calendarScope.isEmpty()'));
    });
    test('workmanagerを依存関係に追加している', () {
      final pubspec = File(_pubspecPath).readAsStringSync();

      expect(pubspec, contains('workmanager:'));
    });

    test('指定した間隔で一意な定期タスクを更新する', () {
      final source = File(_backgroundUpdatePath).readAsStringSync();

      expect(source, contains('registerPeriodicTask'));
      expect(
        source,
        contains('existingWorkPolicy: ExistingPeriodicWorkPolicy.update'),
      );
      expect(source, contains('frequency: frequency'));
      expect(source, contains('memora_android_widget_periodic_update'));
    });

    test('ビルド設定で通常登録のネットワーク制約を選択する', () {
      final source = File(_backgroundUpdatePath).readAsStringSync();

      expect(source, contains('Constraints('));
      expect(source, contains('AppModeBuildConfiguration.fromEnvironment()'));
      expect(source, isNot(contains('SharedPreferencesAppModeStorage')));
      expect(
        source,
        contains('constraints: androidWidgetNetworkConstraints(mode)'),
      );
    });

    test('フォールバックの定期・即時登録にも同じモードの制約を適用する', () {
      final source = File(_fallbackSchedulerPath).readAsStringSync();
      final buildGradle = File(_buildGradlePath).readAsStringSync();

      expect(buildGradle, contains('project.findProperty("dart-defines")'));
      expect(buildGradle, contains('MEMORA_APP_MODE='));
      expect(
        buildGradle,
        contains('buildConfigField("String", "RESOLVED_APP_MODE"'),
      );
      expect(source, isNot(contains('flutter.resolved_app_mode')));
      expect(source, contains('BuildConfig.RESOLVED_APP_MODE'));
      expect(
        source.indexOf('BuildConfig.RESOLVED_APP_MODE'),
        lessThan(source.indexOf('Constraints.Builder()')),
      );
      expect(source, contains('"offline" -> NetworkType.NOT_REQUIRED'));
      expect(source, contains('"online" -> NetworkType.CONNECTED'));
      expect(source, contains('else -> return'));
      expect('.setConstraints(constraints)'.allMatches(source).length, 2);
    });

    test('起動時は保存済みモードの同期やキャッシュ削除を行わない', () {
      final source = File(_mainPath).readAsStringSync();
      expect(
        source,
        isNot(contains('synchronizeAppModeAndAndroidWidgetCache')),
      );
      expect(source, isNot(contains('SharedPreferencesAppModeStorage')));
      expect(source, isNot(contains('cacheStorage.clear()')));
      expect(source, contains('registerAndroidWidgetInteractivityCallback();'));
    });

    test('予定通知の登録とバックグラウンド処理はビルド設定を使う', () {
      final source = File(
        'lib/composition_root/calendar_notification_background.dart',
      ).readAsStringSync();
      expect(source, isNot(contains('SharedPreferencesAppModeStorage')));
      expect(
        'AppModeBuildConfiguration.fromEnvironment()'.allMatches(source).length,
        2,
      );
    });

    test('検証用の短間隔One-offタスクを登録しない', () {
      final source = File(_backgroundUpdatePath).readAsStringSync();

      expect(source, isNot(contains('registerOneOffTask')));
      expect(source, isNot(contains('androidWidgetShortUpdateTaskName')));
      expect(
        source,
        isNot(contains('_registerNextAndroidWidgetShortUpdateTask')),
      );
    });

    test('バックグラウンド更新失敗時も次の通常周期を維持する', () {
      final source = File(_backgroundUpdatePath).readAsStringSync();

      expect(
        source,
        contains('Future<bool> _refreshAndroidWidgetFromBackground()'),
      );
      expect(
        source,
        contains('return await _refreshAndroidWidgetFromBackground();'),
      );
      expect(source, isNot(contains('return false;')));
      expect(source, isNot(contains('preserveExistingCacheOnEmpty: true')));
    });

    test('Firebase初期化を含むバックグラウンド更新全体を例外処理する', () {
      final source = File(_backgroundUpdatePath).readAsStringSync();

      expect(
        source,
        contains(
          'Future<bool> _refreshAndroidWidgetFromBackground() async {\n'
          '  try {',
        ),
      );
    });

    test('Android標準のウィジェット定期更新に依存しない', () {
      final source = File(_widgetInfoPath).readAsStringSync();

      expect(source, contains('android:updatePeriodMillis="0"'));
    });

    test('AlarmManagerで30分間隔の復旧監視を継続する', () {
      final schedulerSource = File(_fallbackSchedulerPath).readAsStringSync();
      final receiverSource = File(_fallbackReceiverPath).readAsStringSync();
      final manifestSource = File(_androidManifestPath).readAsStringSync();

      expect(schedulerSource, contains('AlarmManager'));
      expect(schedulerSource, contains('setInexactRepeating'));
      expect(schedulerSource, contains('FALLBACK_CHECK_INTERVAL_MINUTES'));
      expect(receiverSource, contains('BroadcastReceiver'));
      expect(receiverSource, contains('Intent.ACTION_BOOT_COMPLETED'));
      expect(receiverSource, contains('Intent.ACTION_MY_PACKAGE_REPLACED'));
      expect(
        receiverSource,
        contains('AndroidWidgetUpdateFallbackScheduler.recoverIfOverdue'),
      );
      expect(
        manifestSource,
        contains('android.permission.RECEIVE_BOOT_COMPLETED'),
      );
      expect(manifestSource, contains('.AndroidWidgetUpdateFallbackReceiver'));
    });
  });
}
