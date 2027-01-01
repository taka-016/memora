import 'package:flutter_test/flutter_test.dart';
import 'package:memora/domain/entities/shopping_list_item.dart';

void main() {
  final first = DateTime.utc(2026, 12, 1);
  final last = DateTime.utc(2026, 12, 15);
  final item = ShoppingListItem(id: 'item', groupId: 'group', name: '牛乳');

  test('初回購入を取り消すと購入回数と購入日時が未購入に戻る', () {
    final checked = item.check(first);
    expect(checked.firstPurchasedAt, first);

    final undone = checked.undoCheck(null);
    expect(undone.purchaseCount, 0);
    expect(undone.purchasedAt, isNull);
    expect(undone.firstPurchasedAt, isNull);
  });

  test('購入履歴削除後の購入を初回として記録する', () {
    final listed = item.check(first).register('').check(last).register('');
    final cleared = listed.clearPurchase();
    expect(cleared.purchaseCount, 0);
    expect(cleared.purchasedAt, isNull);
    expect(cleared.firstPurchasedAt, isNull);
    expect(cleared.check(last).firstPurchasedAt, last);
  });

  test('既存データの不明な初回購入日時は次の購入や取り消しで補わない', () {
    final legacy = ShoppingListItem(
      id: 'item',
      groupId: 'group',
      name: '牛乳',
      purchasedAt: first,
      purchaseCount: 2,
    );
    final checked = legacy.check(last);
    expect(checked.purchaseCount, 3);
    expect(checked.firstPurchasedAt, isNull);
    expect(checked.undoCheck(first).firstPurchasedAt, isNull);
  });
}
