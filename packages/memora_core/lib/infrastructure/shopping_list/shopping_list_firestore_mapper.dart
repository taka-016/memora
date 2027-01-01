import 'package:memora_core/application/dtos/shopping_list_item_dto.dart';

class ShoppingListFirestoreMapper {
  static ShoppingListItemDto fromFields(Map<String, Object?> data) {
    final purchasedAt = data[purchasedAtField] as DateTime?;
    final purchaseCount =
        data['purchaseCount'] as int? ?? (purchasedAt == null ? 0 : 1);
    return ShoppingListItemDto(
      id: data['id'] as String,
      groupId: data['groupId'] as String,
      name: data['name'] as String,
      quantity: data['quantity'] as String,
      isListed: data['isListed'] as bool,
      purchasedAt: purchasedAt,
      firstPurchasedAt: data.containsKey(firstPurchasedAtField)
          ? data[firstPurchasedAtField] as DateTime?
          : (purchaseCount == 1 ? purchasedAt : null),
      purchaseCount: purchaseCount,
      createdAt: data['createdAt'] as DateTime?,
      updatedAt: data['updatedAt'] as DateTime?,
      version: data['version'] as int,
    );
  }

  static const collection = 'shopping_list_items';
  static const listedField = 'isListed';
  static const purchasedAtField = 'purchasedAt';
  static const firstPurchasedAtField = 'firstPurchasedAt';

  static int compareUnchecked<T extends Comparable<T>>(
    Map<String, Object?> first,
    Map<String, Object?> second,
  ) {
    final a = first['updatedAt'] as T?;
    final b = second['updatedAt'] as T?;
    final order = a == null
        ? (b == null ? 0 : -1)
        : (b == null ? 1 : a.compareTo(b));
    return order == 0
        ? (first['id'] as String).compareTo(second['id'] as String)
        : order;
  }
}
