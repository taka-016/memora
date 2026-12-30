import 'package:memora_core/application/dtos/shopping_list_item_dto.dart';

import 'group_selection.dart';

typedef ShoppingListLoader = Future<ShoppingListData> Function(String groupId);
typedef ShoppingListData = ({
  List<ShoppingListItemDto> items,
  List<ShoppingListItemDto> history,
});

class ShoppingList {
  const ShoppingList(this.loadGroups, this.load);

  final GroupLoader loadGroups;
  final ShoppingListLoader load;

  static const name = 'get_shopping_list';
  static const schema = {
    'name': name,
    'description':
        '買い物リストで購入が必要な品物と数量、購入済み履歴を取得する。'
        '所属が1件ならグループ名は省略可。groupNamesが返ったら利用者に確認する。',
    'annotations': {'readOnlyHint': true},
    'inputSchema': {
      'type': 'object',
      'properties': {
        'groupName': {'type': 'string', 'description': '所属グループ名（省略可）'},
      },
      'additionalProperties': false,
    },
  };

  Future<Map<String, Object>?> execute(
    String uid,
    Map<String, Object?> input,
  ) async {
    final (group, response) = await selectGroup(
      loadGroups,
      uid,
      parseGroupName(input['groupName']),
      const {},
    );
    if (group == null) return response;
    final data = await load(group.key);
    return {
      'groupName': group.value,
      'items': [
        for (final item in data.items)
          {'id': item.id, 'name': item.name, 'quantity': item.quantity},
      ],
      'history': [
        for (final item in data.history)
          {
            'id': item.id,
            'name': item.name,
            'purchasedAt': item.purchasedAt!.toUtc().toIso8601String(),
          },
      ],
    };
  }
}
