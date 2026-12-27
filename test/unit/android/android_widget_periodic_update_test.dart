import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _backgroundUpdatePath =
    'lib/composition_root/android_widget_background_update.dart';
const _mainPath = 'lib/composition_root/app_bootstrap.dart';
const _fallbackSchedulerPath =
    'android/app/src/main/kotlin/io/github/taka016/memora/AndroidWidgetUpdateFallbackScheduler.kt';
const _fallbackReceiverPath =
    'android/app/src/main/kotlin/io/github/taka016/memora/AndroidWidgetUpdateFallbackReceiver.kt';
const _widgetInfoPath = 'android/app/src/main/res/xml/calendar_widget_info.xml';
const _androidManifestPath = 'android/app/src/main/AndroidManifest.xml';

void main() {
  group('AndroidWidgetPeriodicUpdate', () {
    test('カレンダーの利用者があれば定期更新を回復する', () {
      final source = File(_fallbackSchedulerPath).readAsStringSync();
      expect(source, contains('memora_widget_calendar_selection_scope'));
      expect(source, contains('calendarScope.isEmpty()'));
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

    test('ウィジェットの定期・即時更新にはネットワーク接続が必要', () {
      final source = File(_backgroundUpdatePath).readAsStringSync();
      expect(source, contains('networkType: NetworkType.connected'));

      final fallback = File(_fallbackSchedulerPath).readAsStringSync();
      expect(
        fallback,
        contains('.setRequiredNetworkType(NetworkType.CONNECTED)'),
      );
      expect('.setConstraints(constraints)'.allMatches(fallback).length, 2);
    });

    test('起動時にウィジェットの操作コールバックを登録する', () {
      final source = File(_mainPath).readAsStringSync();
      expect(source, contains('registerAndroidWidgetInteractivityCallback();'));
    });

    test('予定通知の定期更新にはネットワーク接続が必要', () {
      final source = File(
        'lib/composition_root/calendar_notification_background.dart',
      ).readAsStringSync();
      expect(source, contains('networkType: NetworkType.connected'));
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
      final prepareLog = source.indexOf(
        'logger = AppServicesFactory.create().log;',
      );
      expect(prepareLog, greaterThanOrEqualTo(0));
      expect(
        prepareLog,
        lessThan(
          source.indexOf('return await _refreshAndroidWidgetFromBackground();'),
        ),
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
