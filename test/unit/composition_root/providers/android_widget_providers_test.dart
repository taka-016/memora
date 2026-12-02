import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memora/application/usecases/android_widget/refresh_android_widget_caches_usecase.dart';
import 'package:memora/composition_root/providers/android_widget_providers.dart';
import 'package:memora/composition_root/providers/calendar_widget_providers.dart';

void main() {
  for (final installed in [false, true]) {
    test('配置=$installedの場合の全ウィジェット更新をカレンダー取得へつなぐ', () async {
      var calls = 0;
      final container = ProviderContainer(
        overrides: [
          loadInstalledAndroidWidgetKindsProvider.overrideWithValue(
            () async => {if (installed) AndroidWidgetKind.calendar},
          ),
          refreshCalendarWidgetProvider.overrideWithValue((
            date, {
            afterRestore = false,
            force = false,
            afterMutation = false,
            moveToToday = false,
          }) async {
            expect(afterMutation, isTrue);
            expect(force, isTrue);
            calls++;
          }),
        ],
      );
      addTearDown(container.dispose);
      await container.read(refreshSelectedAndroidWidgetCacheProvider)();
      expect(calls, installed ? 1 : 0);
    });
  }
  test('Android以外では取得依存を生成しない', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await container.read(refreshCalendarWidgetProvider)(null);
  });
}
