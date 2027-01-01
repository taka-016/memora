class ShoppingListItemDto {
  const ShoppingListItemDto({
    required this.id,
    required this.groupId,
    required this.name,
    required this.quantity,
    required this.isListed,
    required this.purchasedAt,
    this.firstPurchasedAt,
    required this.version,
    this.purchaseCount = 0,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String groupId;
  final String name;
  final String quantity;
  final bool isListed;
  final DateTime? purchasedAt;
  final DateTime? firstPurchasedAt;
  final int version;
  final int purchaseCount;
  final DateTime? createdAt;
  final DateTime? updatedAt;
}
