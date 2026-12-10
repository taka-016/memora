import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memora/domain/entities/shopping_list_item.dart';
import 'package:memora/infrastructure/database/offline_database.dart';
import 'package:memora/infrastructure/shopping_list/sqlite_shopping_list_store.dart';
import 'package:memora/application/mappers/shopping_list_item_mapper.dart';
import 'package:memora/application/usecases/shopping_list/shopping_list_usecases.dart';

void main() {
  late OfflineDatabase database;
  late SqliteShoppingListStore store;

  setUp(() {
    database = OfflineDatabase(NativeDatabase.memory());
    store = SqliteShoppingListStore(database);
    addTearDown(database.close);
  });

  test('未チェックの品物は更新日時の古い順になり、編集と再登録で末尾へ移る', () async {
    final milk = ShoppingListItem(id: 'milk', groupId: 'group', name: '牛乳');
    final eggs = ShoppingListItem(id: 'eggs', groupId: 'group', name: '卵');
    await store.add(milk);
    await store.add(eggs);
    final rows = await database.rows('shopping_list_items');
    for (final row in rows) {
      expect(row['updated_at'], isNotNull);
      expect(row['purchased_at'], isNull);
    }
    final old = DateTime.utc(2020).microsecondsSinceEpoch;
    await database.updateRow('shopping_list_items', milk.id, {
      'updated_at': old,
    });
    await database.updateRow('shopping_list_items', eggs.id, {
      'updated_at': old + 1,
    });
    Future<List<String>> order() async =>
        (await store.watchUnchecked('group').first)
            .map((item) => item.id)
            .toList();
    expect(await order(), ['milk', 'eggs']);
    final edited = milk.edit('牛乳', '2本');
    await store.update(milk, edited);
    final editedItems = await store.watchUnchecked('group').first;
    expect(editedItems.map((item) => item.id), ['eggs', 'milk']);
    expect(editedItems.last.quantity, '2本');
    final checked = eggs.check(DateTime.utc(2026, 11, 29));
    await store.update(eggs, checked);
    await database.updateRow('shopping_list_items', milk.id, {
      'updated_at': old,
    });
    await store.add(eggs);
    expect(await order(), ['milk', 'eggs']);
    expect(
      (await database.rows(
        'shopping_list_items',
        where: 'id = ?',
        args: [eggs.id],
      )).single['updated_at'],
      greaterThan(old),
    );
  });

  test('同じ品物を再登録しても1件にまとまり、購入履歴だけを一度で削除できる', () async {
    final item = ShoppingListItem(
      id: 'item',
      groupId: 'group',
      name: '牛乳',
      quantity: '2本',
    );
    await store.add(item);
    final checked = item.check(DateTime.utc(2026, 11, 25));
    await store.update(item, checked);
    expect(await store.watchUnchecked('group').first, isEmpty);
    await expectLater(store.delete(item), throwsException);

    await store.add(
      ShoppingListItem(id: 'new', groupId: 'group', name: ' 牛乳 '),
    );
    final active = ShoppingListItemMapper.toEntity(
      (await store.watchUnchecked('group').first).single,
    );
    expect(active.id, item.id);
    expect(active.quantity, isEmpty);
    expect(
      (await store.getHistory('group')).items.single.purchasedAt!.toUtc(),
      checked.purchasedAt,
    );
    expect(await database.rows('shopping_list_items'), hasLength(1));

    final boughtAgain = active.check(DateTime.utc(2026, 11, 26));
    await store.update(active, boughtAgain);
    await store.update(boughtAgain, boughtAgain.undoCheck(active.purchasedAt));
    final restored = ShoppingListItemMapper.toEntity(
      (await store.watchUnchecked('group').first).single,
    );
    expect(restored.purchasedAt!.toUtc(), checked.purchasedAt);
    await DeleteShoppingHistoryUseCase(store)
        .execute(ShoppingListItemMapper.toDto(restored));
    expect((await store.getHistory('group')).items, isEmpty);
    expect((await store.watchUnchecked('group').first).single.name, '牛乳');
  });

  test('一覧から削除しても購入履歴は残り、履歴を削除すると品物も消える', () async {
    const groupId = 'group';
    await AddShoppingItemUseCase(store).execute(groupId, '牛乳', '2本');
    final original = ShoppingListItemMapper.toEntity(
      (await store.watchUnchecked(groupId).first).single,
    );
    await store.update(original, original.check(DateTime.utc(2026, 11, 25)));
    await AddShoppingItemUseCase(store).execute(groupId, '牛乳', '');
    final listed = (await store.watchUnchecked(groupId).first).single;
    await DeleteShoppingItemUseCase(store).execute(listed);
    expect(await store.watchUnchecked(groupId).first, isEmpty);
    final history = (await store.getHistory(groupId)).items.single;
    expect(history.id, listed.id);
    await DeleteShoppingHistoryUseCase(store).execute(history);
    expect(await database.rows('shopping_list_items'), isEmpty);
  });

  test('購入履歴をグループ別に購入日の降順で30件ずつ取得する', () async {
    final firstPurchase = DateTime.utc(2026, 11, 1);
    for (var index = 0; index < 32; index++) {
      final item = ShoppingListItem(
        id: 'item-$index',
        groupId: 'group',
        name: '品物$index',
      );
      await store.add(item);
      await store.update(
        item,
        item.check(firstPurchase.add(Duration(days: index))),
      );
    }
    final other = ShoppingListItem(id: 'other', groupId: 'other', name: '品物0');
    await store.add(other);
    await store.update(other, other.check(firstPurchase));

    final firstPage = await store.getHistory('group');
    expect(firstPage.items.first.id, 'item-31');
    expect(firstPage.items.length, 30);
    final nextPage = await store.getHistory('group', after: firstPage.next);
    expect(nextPage.items.map((item) => item.id), ['item-1', 'item-0']);
    expect(nextPage.next, isNull);
  });

  test('同名の品物への改名と同時追加を拒否する', () async {
    final milk = ShoppingListItem(id: 'milk', groupId: 'group', name: '牛乳');
    final eggs = ShoppingListItem(id: 'eggs', groupId: 'group', name: '卵');
    await Future.wait([store.add(milk), store.add(eggs)]);
    await expectLater(
      store.add(ShoppingListItem(id: 'other', groupId: 'group', name: '牛乳')),
      throwsException,
    );
    await expectLater(store.update(eggs, eggs.edit('牛乳', '')), throwsException);
    expect(
      (await store.watchUnchecked('group').first).map((item) => item.name),
      unorderedEquals(['牛乳', '卵']),
    );
  });
}
