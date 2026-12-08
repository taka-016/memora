import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memora/application/services/offline_backup_restore_operation_lock.dart';
import 'package:memora/composition_root/android_widget_composition_root.dart';
import 'package:memora/infrastructure/database/offline_database.dart';
import 'package:memora/infrastructure/config/app_mode_build_configuration.dart';
import 'package:memora/application/models/app_mode.dart';
import 'package:memora/application/services/app_mode_resolver.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/test_exception.dart';
import 'android_widget_composition_root_test.mocks.dart';

@GenerateNiceMocks([MockSpec<OfflineDatabase>()])
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final configuration = AppModeBuildConfiguration.fromEnvironment();
  final buildMode = const AppModeResolver().resolve(
    forcedMode: configuration.forcedMode,
  );

  setUp(() {
    SharedPreferences.setMockInitialValues({'resolved_app_mode': 'offline'});
  });

  for (final failInitialization in [false, true]) {
    test(
      '${failInitialization ? '初期化' : '更新'}失敗時もDBの終了完了を待つ',
      skip: buildMode != AppMode.offline,
      () async {
        final database = MockOfflineDatabase();
        final closing = Completer<void>();
        final release = Completer<void>();
        final failure = TestException('処理失敗');
        if (failInitialization) {
          when(database.initialize()).thenThrow(failure);
        }
        when(database.close()).thenAnswer((_) {
          closing.complete();
          return release.future;
        });
        var completed = false;
        final operation = withAndroidWidgetDependencies(
          (handler, _) async {
            throw failure;
          },
          createOfflineDatabase: () => database,
          recoverPendingRestore: (_) async {},
          retryPendingRestore: (_) async {},
          operationLock: _TestOperationLock(),
        );
        final assertion = expectLater(operation, throwsA(same(failure)));
        final tracked = assertion.whenComplete(() => completed = true);
        await closing.future;
        expect(completed, isFalse);
        release.complete();
        await tracked;
        verify(database.close()).called(1);
      },
    );
  }

  test(
    '復元後同期の再試行に失敗してもウィジェット操作を実行する',
    skip: buildMode != AppMode.offline,
    () async {
      final database = OfflineDatabase(NativeDatabase.memory());
      var actionCalled = false;

      await withAndroidWidgetDependencies(
        (handler, _) async {
          actionCalled = true;
        },
        createOfflineDatabase: () => database,
        recoverPendingRestore: (_) async {},
        retryPendingRestore: (_) async {
          throw TestException('定期更新の再登録に失敗');
        },
        operationLock: _TestOperationLock(),
      );

      expect(actionCalled, isTrue);
    },
  );

  test('ウィジェット操作中は次の復元後同期を開始しない', skip: buildMode != AppMode.offline, () async {
    final database = OfflineDatabase(NativeDatabase.memory());
    final operationLock = _TestOperationLock();
    final actionStarted = Completer<void>();
    final releaseAction = Completer<void>();
    var restoreStarted = false;

    final widget = withAndroidWidgetDependencies(
      (handler, _) async {
        actionStarted.complete();
        await releaseAction.future;
      },
      createOfflineDatabase: () => database,
      recoverPendingRestore: (_) async {},
      retryPendingRestore: (_) async {},
      operationLock: operationLock,
    );
    await actionStarted.future;
    final restore = operationLock.run(() async {
      restoreStarted = true;
    });
    try {
      await Future<void>.value();
      expect(restoreStarted, isFalse);
    } finally {
      releaseAction.complete();
      await Future.wait([widget, restore]);
    }
    expect(restoreStarted, isTrue);
  });

  for (final savedMode in [null, 'online', 'unknown']) {
    test(
      '保存済みモードが$savedModeでもオフラインビルドのウィジェットを更新する',
      skip: buildMode != AppMode.offline,
      () async {
        SharedPreferences.setMockInitialValues({
          'resolved_app_mode': ?savedMode,
        });
        final database = OfflineDatabase(NativeDatabase.memory());
        var actionCalled = false;

        await withAndroidWidgetDependencies(
          (handler, _) async {
            actionCalled = true;
          },
          createOfflineDatabase: () => database,
          recoverPendingRestore: (_) async {},
          retryPendingRestore: (_) async {},
          operationLock: _TestOperationLock(),
        );

        expect(actionCalled, isTrue);
        final preferences = await SharedPreferences.getInstance();
        expect(preferences.getString('resolved_app_mode'), savedMode);
      },
    );
  }
}

class _TestOperationLock implements OfflineBackupRestoreOperationLock {
  Future<void> _previous = Future<void>.value();

  @override
  Future<T> run<T>(Future<T> Function() action) async {
    final previous = _previous;
    final completed = Completer<void>();
    _previous = completed.future;
    await previous;
    try {
      return await action();
    } finally {
      completed.complete();
    }
  }
}
