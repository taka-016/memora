import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memora/application/services/android_widget_update_interval_storage.dart';
import 'package:memora/application/usecases/android_widget/update_android_widget_interval_usecase.dart';
import 'package:memora/composition_root/providers/android_widget_providers.dart';
import 'package:memora/presentation/features/setting/settings.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../../../../helpers/test_exception.dart';
import 'settings_provider_test.mocks.dart';

@GenerateMocks([
  AndroidWidgetUpdateIntervalStorage,
  UpdateAndroidWidgetIntervalUsecase,
])
void main() {
  late MockAndroidWidgetUpdateIntervalStorage intervalStorage;
  late MockUpdateAndroidWidgetIntervalUsecase updateIntervalUsecase;
  late ProviderContainer container;
  setUp(() {
    intervalStorage = MockAndroidWidgetUpdateIntervalStorage();
    updateIntervalUsecase = MockUpdateAndroidWidgetIntervalUsecase();
    container = ProviderContainer(
      overrides: [
        androidWidgetUpdateIntervalStorageProvider.overrideWithValue(
          intervalStorage,
        ),
        updateAndroidWidgetIntervalUsecaseProvider.overrideWithValue(
          updateIntervalUsecase,
        ),
      ],
    );
  });
  tearDown(() => container.dispose());
  group('androidWidgetUpdateIntervalProvider', () {
    test('初期値を取得する', () async {
      when(intervalStorage.load())
          .thenAnswer((_) async => AndroidWidgetUpdateInterval.every24Hours);
      final subscription = container.listen(
        androidWidgetUpdateIntervalProvider,
        (_, _) {},
      );
      addTearDown(subscription.close);

      expect(
        (await container.read(androidWidgetUpdateIntervalProvider.future))
            .interval,
        AndroidWidgetUpdateInterval.every24Hours,
      );
    });

    test('初期取得失敗後にProviderを再構築して再試行できる', () async {
      when(intervalStorage.load()).thenThrow(TestException('取得失敗'));
      final subscription = container.listen(
        androidWidgetUpdateIntervalProvider,
        (_, _) {},
      );
      addTearDown(subscription.close);

      await expectLater(
        container.read(androidWidgetUpdateIntervalProvider.future),
        throwsA(isA<TestException>()),
      );

      when(intervalStorage.load())
          .thenAnswer((_) async => AndroidWidgetUpdateInterval.every6Hours);
      container.invalidate(androidWidgetUpdateIntervalProvider);

      expect(
        (await container.read(androidWidgetUpdateIntervalProvider.future))
            .interval,
        AndroidWidgetUpdateInterval.every6Hours,
      );
      verify(intervalStorage.load()).called(2);
    });

    test('保存中は現在値を維持して連続保存を受け付けない', () async {
      when(intervalStorage.load())
          .thenAnswer((_) async => AndroidWidgetUpdateInterval.every24Hours);
      final completer = Completer<void>();
      when(
        updateIntervalUsecase.execute(AndroidWidgetUpdateInterval.every6Hours),
      ).thenAnswer((_) => completer.future);
      final subscription = container.listen(
        androidWidgetUpdateIntervalProvider,
        (_, _) {},
      );
      addTearDown(subscription.close);
      await container.read(androidWidgetUpdateIntervalProvider.future);
      final notifier = container.read(
        androidWidgetUpdateIntervalProvider.notifier,
      );

      final firstSave = notifier.save(AndroidWidgetUpdateInterval.every6Hours);
      await container.pump();
      final secondSave = await notifier.save(
        AndroidWidgetUpdateInterval.every3Hours,
      );

      final savingState = container.read(androidWidgetUpdateIntervalProvider);
      expect(savingState.requireValue.isSaving, isTrue);
      expect(
        savingState.requireValue.interval,
        AndroidWidgetUpdateInterval.every24Hours,
      );
      expect(secondSave, isFalse);
      verifyNever(
        updateIntervalUsecase.execute(AndroidWidgetUpdateInterval.every3Hours),
      );

      completer.complete();
      expect(await firstSave, isTrue);
      expect(
        container
            .read(androidWidgetUpdateIntervalProvider)
            .requireValue
            .interval,
        AndroidWidgetUpdateInterval.every6Hours,
      );
    });

    test('保存失敗時は表示値を維持し、同じ操作を再試行できる', () async {
      when(intervalStorage.load())
          .thenAnswer((_) async => AndroidWidgetUpdateInterval.every24Hours);
      when(
        updateIntervalUsecase.execute(AndroidWidgetUpdateInterval.every6Hours),
      ).thenThrow(TestException('保存失敗'));
      final subscription = container.listen(
        androidWidgetUpdateIntervalProvider,
        (_, _) {},
      );
      addTearDown(subscription.close);
      await container.read(androidWidgetUpdateIntervalProvider.future);
      final notifier = container.read(
        androidWidgetUpdateIntervalProvider.notifier,
      );

      await expectLater(
        notifier.save(AndroidWidgetUpdateInterval.every6Hours),
        throwsA(isA<TestException>()),
      );
      expect(
        container
            .read(androidWidgetUpdateIntervalProvider)
            .requireValue
            .interval,
        AndroidWidgetUpdateInterval.every24Hours,
      );

      when(
        updateIntervalUsecase.execute(AndroidWidgetUpdateInterval.every6Hours),
      ).thenAnswer((_) async {});
      expect(
        await notifier.save(AndroidWidgetUpdateInterval.every6Hours),
        isTrue,
      );
      expect(
        container
            .read(androidWidgetUpdateIntervalProvider)
            .requireValue
            .interval,
        AndroidWidgetUpdateInterval.every6Hours,
      );
      verify(
        updateIntervalUsecase.execute(AndroidWidgetUpdateInterval.every6Hours),
      ).called(2);
    });
  });
}
