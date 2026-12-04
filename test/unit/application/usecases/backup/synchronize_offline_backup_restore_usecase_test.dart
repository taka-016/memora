import 'package:flutter_test/flutter_test.dart';
import 'package:memora/application/models/offline_backup_snapshot.dart';
import 'package:memora/application/usecases/backup/synchronize_offline_backup_restore_usecase.dart';

import '../../../../helpers/test_exception.dart';

void main() {
  const snapshot = OfflineBackupSnapshot(
    formatVersion: OfflineBackupSnapshot.currentFormatVersion,
    databaseSchemaVersion: 1,
    currentMember: OfflineBackupCurrentMember(
      id: 'member-1',
      accountId: 'account-1',
      displayName: '本人',
    ),
    settings: OfflineBackupSettings(
      androidWidgetUpdateIntervalMinutes: 360,
      showAge: true,
      showGrade: true,
      showYakudoshi: true,
    ),
    tables: {},
  );

  for (final register in [false, true]) {
    test('復元後にカレンダーを再構築し定期登録=$registerを守る', () async {
      final calls = <String>[];
      final usecase = SynchronizeOfflineBackupRestoreUsecase(
        refreshCalendarCache: () async {
          calls.add('カレンダー');
        },
        registerPeriodicUpdateTask: (duration) async {
          expect(duration, const Duration(hours: 6));
          calls.add('定期登録');
        },
      );
      await usecase.execute(snapshot, registerPeriodicTask: register);
      expect(calls, ['カレンダー', if (register) '定期登録']);
    });
  }
  test('キャッシュ更新に失敗しても定期登録を試し元の失敗を伝える', () async {
    var registered = false;
    final failure = TestException('更新失敗');
    final usecase = SynchronizeOfflineBackupRestoreUsecase(
      refreshCalendarCache: () async => throw failure,
      registerPeriodicUpdateTask: (_) async {
        registered = true;
      },
    );
    await expectLater(usecase.execute(snapshot), throwsA(same(failure)));
    expect(registered, isTrue);
  });
}
