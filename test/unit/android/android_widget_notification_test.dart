import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _toastHandlerPath =
    'packages/memora_android_widget_toast/android/src/main/kotlin/io/github/taka016/memora/AndroidWidgetToastMethodChannelHandler.kt';
const _toastPluginPath =
    'packages/memora_android_widget_toast/android/src/main/kotlin/io/github/taka016/memora/AndroidWidgetToastPlugin.kt';
const _toastPluginPubspecPath =
    'packages/memora_android_widget_toast/pubspec.yaml';

void main() {
  group('AndroidWidgetNotification', () {
    test('背景FlutterEngineでも使うToast用Flutterプラグインを登録している', () {
      final handlerSource = File(_toastHandlerPath).readAsStringSync();
      final pluginSource = File(_toastPluginPath).readAsStringSync();
      final pubspec = File(_toastPluginPubspecPath).readAsStringSync();

      expect(pubspec, contains('pluginClass: AndroidWidgetToastPlugin'));
      expect(pluginSource, contains('AndroidWidgetToastMethodChannelHandler'));
      expect(handlerSource, contains('Toast.makeText'));
      expect(handlerSource, contains('context.applicationContext'));
    });
  });
}
