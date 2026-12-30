import 'package:memora_core/application/dtos/shopping_list_item_dto.dart';

class ShoppingListFirestoreMapper {
  static ShoppingListItemDto fromFields(Map<String, Object?> data) {
    return ShoppingListItemDto(
      id: data['id'] as String,
      groupId: data['groupId'] as String,
      name: data['name'] as String,
      quantity: data['quantity'] as String,
      isListed: data['isListed'] as bool,
      purchasedAt: data['purchasedAt'] as DateTime?,
      version: data['version'] as int,
    );
  }
}
