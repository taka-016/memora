import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memora/application/dtos/shopping_list_item_dto.dart';
import 'package:memora/application/mappers/shopping_list_item_mapper.dart';
import 'package:memora/application/queries/shopping_list_query_service.dart';
import 'package:memora/application/usecases/shopping_list/shopping_list_usecases.dart';
import 'package:memora/composition_root/providers/shopping_list_providers.dart';
import 'package:memora/domain/entities/shopping_list_item.dart';
import 'package:memora/presentation/notifiers/shopping_list/shopping_list_notifier.dart';

import '../../../../helpers/test_exception.dart';

void main() {
  test('購入履歴の検索は取得失敗で停止し再試行で後続ページを取得する', () async {
    final milk = ShoppingListItemMapper.toDto(
      ShoppingListItem(
        id: 'milk',
        groupId: 'group',
        name: '牛乳',
      ).check(DateTime.utc(2026, 11, 25)),
    );
    final cursor = ShoppingHistoryCursor(milk);
    var requests = 0;
    final queryService = _ShoppingHistoryQueryService((after) {
      requests++;
      if (after == null) return (items: [milk], next: cursor);
      if (requests == 2) throw TestException('購入履歴の取得に失敗しました');
      return (items: [], next: null);
    });
    final container = ProviderContainer(
      overrides: [
        watchUncheckedShoppingItemsUseCaseProvider.overrideWithValue(
          WatchUncheckedShoppingItemsUseCase(queryService),
        ),
        getShoppingHistoryUseCaseProvider.overrideWithValue(
          GetShoppingHistoryUseCase(queryService),
        ),
      ],
    );
    addTearDown(container.dispose);
    final provider = shoppingListNotifierProvider('group');
    container.listen(provider, (_, _) {});
    final notifier = container.read(provider.notifier);
    await notifier.loadHistory(refresh: true);

    await notifier.setHistorySearch('乳');
    expect(requests, 2);
    expect(container.read(provider).history.hasError, isTrue);

    await notifier.loadHistory();
    expect(requests, 3);
    expect(container.read(provider).history.hasError, isFalse);
    expect(container.read(provider).historySearch, '乳');
    expect(container.read(provider).visibleHistoryItems, [milk]);
  });
}

class _ShoppingHistoryQueryService implements ShoppingListQueryService {
  _ShoppingHistoryQueryService(this.readPage);

  final ShoppingHistoryPage Function(ShoppingHistoryCursor?) readPage;

  @override
  Stream<List<ShoppingListItemDto>> watchUnchecked(String groupId) =>
      const Stream.empty();

  @override
  Future<ShoppingHistoryPage> getHistory(
    String groupId, {
    ShoppingHistoryCursor? after,
  }) async => readPage(after);
}
