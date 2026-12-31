import 'package:memora_core/application/dtos/shopping_list_item_dto.dart';

const shoppingHistoryPageSize = 30;

class ShoppingHistoryCursor {
  ShoppingHistoryCursor(ShoppingListItemDto item)
    : this.position(name: item.name, purchasedAt: item.purchasedAt!);

  const ShoppingHistoryCursor.position({
    required this.name,
    required this.purchasedAt,
  });

  final String name;
  final DateTime purchasedAt;
}

typedef ShoppingHistoryPage = ({
  List<ShoppingListItemDto> items,
  ShoppingHistoryCursor? next,
});

abstract class ShoppingListQueryService {
  Stream<List<ShoppingListItemDto>> watchUnchecked(String groupId);
  Future<ShoppingHistoryPage> getHistory(
    String groupId, {
    ShoppingHistoryCursor? after,
  });
}
