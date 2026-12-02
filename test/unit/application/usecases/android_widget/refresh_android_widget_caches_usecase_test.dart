import 'package:flutter_test/flutter_test.dart';
import 'package:memora/application/usecases/android_widget/refresh_android_widget_caches_usecase.dart';

void main() {
  for (final installed in [false, true]) {
    test('カレンダー配置=$installedに応じて必要な場合だけ更新する', () async {
      var refreshed = 0;
      final usecase = RefreshAndroidWidgetCachesUsecase(
        loadInstalledKinds: () async => {
          if (installed) AndroidWidgetKind.calendar,
        },
        refreshCalendar: () async {
          refreshed++;
        },
      );
      await usecase.execute();
      expect(refreshed, installed ? 1 : 0);
    });
  }
}
