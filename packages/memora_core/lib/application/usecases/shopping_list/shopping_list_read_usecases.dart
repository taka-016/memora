import 'package:memora_core/application/dtos/shopping_list_item_dto.dart';
import 'package:memora_core/application/queries/shopping_list_query_service.dart';

class WatchUncheckedShoppingItemsUseCase {
  const WatchUncheckedShoppingItemsUseCase(this._query);
  final ShoppingListQueryService _query;

  Stream<List<ShoppingListItemDto>> execute(String groupId) =>
      _query.watchUnchecked(groupId);
}

class GetShoppingHistoryUseCase {
  const GetShoppingHistoryUseCase(this._query);
  final ShoppingListQueryService _query;

  Future<ShoppingHistoryPage> execute(
    String groupId, {
    ShoppingHistoryCursor? after,
  }) => _query.getHistory(groupId, after: after);
}
