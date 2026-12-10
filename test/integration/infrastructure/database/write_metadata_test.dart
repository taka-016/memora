import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memora/infrastructure/database/offline_database.dart';

void main() {
  late OfflineDatabase db;
  setUp(() {
    db = OfflineDatabase(NativeDatabase.memory());
    addTearDown(db.close);
  });

  test('すべてのテーブルが作成日時と更新日時を持つ', () async {
    await db.initialize();
    for (final table in db.allTables) {
      final columns = table.$columns.map((column) => column.$name);
      expect(
        columns,
        containsAll(['created_at', 'updated_at']),
        reason: table.actualTableName,
      );
    }
  });

  test('共通保存と直接SQLのどちらも作成日時を保って更新日時を更新する', () async {
    final old = DateTime.utc(2020).microsecondsSinceEpoch;
    await db.insertRow('groups', {
      'id': 'g',
      'owner_id': 'm',
      'name': '家族',
      'created_at': old,
      'updated_at': old,
    });
    await db.updateRow('groups', 'g', {'name': '変更'});
    final group = (await db.rows('groups')).single;
    expect(group['created_at'], old);
    expect(group['updated_at'], greaterThan(old));

    await db.customStatement(
      'INSERT INTO group_members (group_id, member_id, is_administrator, '
      'order_index, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?)',
      ['g', 'm', 0, 0, old, old],
    );
    await db.customStatement(
      'UPDATE group_members SET order_index = 1 WHERE group_id = ? AND member_id = ?',
      ['g', 'm'],
    );
    final membership = (await db.rows('group_members')).single;
    expect(membership['created_at'], old);
    expect(membership['updated_at'], greaterThan(old));

    await db.insertRow('members', {'id': 'm', 'display_name': '本人'});
    final member = (await db.rows('members')).single;
    expect(member['created_at'], isA<int>());
    expect(member['updated_at'], member['created_at']);
  });
}
