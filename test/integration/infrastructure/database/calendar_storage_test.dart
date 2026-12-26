import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memora/infrastructure/database/offline_database.dart';

void main() {
  late OfflineDatabase db;
  late bool previousWarningSetting;
  setUp(() {
    previousWarningSetting = driftRuntimeOptions.dontWarnAboutMultipleDatabases;
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });
  tearDown(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = previousWarningSetting;
  });
  setUp(() async {
    db = OfflineDatabase(NativeDatabase.memory());
    await db.insertRow('members', {'id': 'self', 'display_name': '本人'});
    for (final id in ['family', 'friends']) {
      await db.insertRow('groups', {'id': id, 'owner_id': 'self', 'name': id});
    }
  });
  tearDown(() => db.close());

  Future<void> label(String id, String group) => db.insertRow(
    'calendar_labels',
    {'id': id, 'group_id': group, 'name': '家族全員', 'color': '#123ABC'},
  );
  Map<String, Object?> event({
    String labelId = 'label',
    String title = '旅行',
    int end = 2,
  }) => {
    'id': 'event',
    'group_id': 'family',
    'label_id': labelId,
    'label_type': 'custom',
    'title': title,
    'start_date_time': 1,
    'end_date_time': end,
    'is_all_day': 1,
  };

  test('同じグループのラベルだけを参照でき使用中のラベル削除を拒否する', () async {
    await label('label', 'family');
    await label('other', 'friends');
    await expectLater(
      db.insertRow('calendar_events', event(labelId: 'other')),
      throwsA(isA<Exception>()),
    );
    await db.insertRow('calendar_events', event());
    await expectLater(
      db.deleteRows('calendar_labels', 'id', 'label'),
      throwsA(isA<Exception>()),
    );
    await db.updateRow('calendar_labels', 'label', {
      'name': '全員',
      'color': '#FFFFFF',
    });
    expect((await db.rows('calendar_events')).single['label_id'], 'label');
    await db.deleteRows('groups', 'id', 'family');
    expect((await db.rows('calendar_events')).single['group_id'], 'family');
    expect(await db.rows('calendar_labels'), hasLength(2));
    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
  });

  test('復元でも空タイトル・逆転期間・不正な色と終日区分を拒否する', () async {
    await label('label', 'family');
    for (final row in [
      event(title: '  '),
      event(end: 0),
      {...event(), 'is_all_day': 2},
    ]) {
      await expectLater(
        db.insertRow('calendar_events', row),
        throwsA(isA<Exception>()),
      );
    }
    await expectLater(
      db.updateRow('calendar_labels', 'label', {'color': '#GGGGGG'}),
      throwsA(isA<Exception>()),
    );
  });

  test('文字色は任意のRGB色を保存し不正な色を拒否する', () async {
    await label('label', 'family');
    await db.updateRow('calendar_labels', 'label', {'text_color': '#Ab12Cd'});
    expect((await db.rows('calendar_labels')).single['text_color'], '#Ab12Cd');
    await expectLater(
      db.updateRow('calendar_labels', 'label', {'text_color': '#GGGGGG'}),
      throwsA(isA<Exception>()),
    );
  });

  test('旧DBの誕生日と旅行日を日本時間の年月日に一度だけ変換する', () async {
    final dir = await Directory.systemTemp.createTemp();
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/dates.sqlite');
    final old = OfflineDatabase(NativeDatabase(file));
    final midnight = DateTime.utc(1999, 12, 31, 15).microsecondsSinceEpoch;
    await old.insertRow('members', {
      'id': 'm',
      'display_name': '本人',
      'birthday': midnight,
    });
    await old.insertRow('trip_entries', {
      'id': 't',
      'group_id': 'g',
      'year': 2000,
      'start_date': midnight,
    });
    await old.customStatement(
      'ALTER TABLE itinerary_items DROP COLUMN start_time_zone',
    );
    await old.customStatement(
      'ALTER TABLE itinerary_items DROP COLUMN end_time_zone',
    );
    await old.customStatement(
      'ALTER TABLE calendar_events DROP COLUMN single_time_zone',
    );
    await old.customStatement(
      'ALTER TABLE calendar_events DROP COLUMN end_time_zone',
    );
    await old.customStatement('PRAGMA user_version = 18');
    await old.close();
    for (var i = 0; i < 2; i++) {
      final current = OfflineDatabase(NativeDatabase(file));
      try {
        expect((await current.rows('members')).single['birthday'], 20000101);
        final trip = (await current.rows('trip_entries')).single;
        expect(trip['start_date'], 20000101);
        expect(trip['end_date'], null);
      } finally {
        await current.close();
      }
    }
  });

  for (final version in [1, 2]) {
    test('旧バージョン$versionのDBは移行せず拒否する', () async {
      final directory = await Directory.systemTemp.createTemp('memora-old-db-');
      addTearDown(() => directory.delete(recursive: true));
      final file = File('${directory.path}/old.sqlite');
      var old = OfflineDatabase(NativeDatabase(file));
      await old.initialize();
      await old.customStatement('DROP TABLE calendar_events');
      await old.customStatement('DROP TABLE calendar_labels');
      if (version == 2) {
        await old.customStatement(
          'CREATE TABLE calendar_labels (id TEXT PRIMARY KEY, group_id TEXT NOT NULL, name TEXT NOT NULL, color TEXT NOT NULL, UNIQUE(id, group_id))',
        );
      }
      await old.customStatement('PRAGMA user_version = $version');
      await old.close();
      old = OfflineDatabase(NativeDatabase(file));
      addTearDown(old.close);
      await expectLater(old.initialize(), throwsStateError);
    });
  }
}
