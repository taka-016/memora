import 'dart:convert';

import 'package:memora_core/application/dtos/shopping_list_item_dto.dart';
import 'package:memora_core/application/queries/shopping_list_query_service.dart';
import 'package:memora_core/application/usecases/shopping_list/shopping_list_read_usecases.dart';

import 'group_selection.dart';

class ShoppingList {
  const ShoppingList(this.loadGroups, this.query);

  final GroupLoader loadGroups;
  final ShoppingListQueryService query;

  static const name = 'get_shopping_list';
  static const schema = {
    'name': name,
    'description':
        '買い物リストで購入が必要な品物と数量、購入済み履歴を取得する。品物ごとに作成日時、更新日時、初回購入日時（firstPurchasedAt）、最終購入日時と購入回数を返す。'
        '未購入または初回購入日時が不明な品物ではfirstPurchasedAtはnull。'
        '所属が1件ならグループ名は省略可。groupNamesが返ったら利用者に確認する。'
        '履歴の続きを取得するにはnextHistoryCursorを同じグループのhistoryCursorに指定する。',
    'annotations': {'readOnlyHint': true},
    'inputSchema': {
      'type': 'object',
      'properties': {
        'groupName': {'type': 'string', 'description': '所属グループ名（省略可）'},
        'historyCursor': {
          'type': 'string',
          'description': '前の応答のnextHistoryCursor（省略可）',
        },
      },
      'additionalProperties': false,
    },
  };

  Future<Map<String, Object>?> execute(
    String uid,
    Map<String, Object?> input,
  ) async {
    final rawCursor = input['historyCursor'];
    final (group, response) = await selectGroup(
      loadGroups,
      uid,
      parseGroupName(input['groupName']),
      {if (rawCursor is String) 'historyCursor': rawCursor},
    );
    if (group == null) return response;
    final after = rawCursor == null ? null : _parseCursor(rawCursor, group.key);
    final (items, history) = await (
      WatchUncheckedShoppingItemsUseCase(query).execute(group.key).first,
      GetShoppingHistoryUseCase(query).execute(group.key, after: after),
    ).wait;
    final next = history.next;
    return {
      'groupName': group.value,
      'items': [
        for (final item in items)
          {..._itemFields(item), 'quantity': item.quantity},
      ],
      if (next != null)
        'nextHistoryCursor': base64Url.encode(
          utf8.encode(
            jsonEncode([
              group.key,
              next.name,
              next.purchasedAt.toUtc().toIso8601String(),
            ]),
          ),
        ),
      'history': [for (final item in history.items) _itemFields(item)],
    };
  }

  Map<String, Object?> _itemFields(ShoppingListItemDto item) => {
    'id': item.id,
    'name': item.name,
    'createAt': item.createdAt?.toUtc().toIso8601String(),
    'updateAt': item.updatedAt?.toUtc().toIso8601String(),
    'firstPurchasedAt': item.firstPurchasedAt?.toUtc().toIso8601String(),
    'purchasedAt': item.purchasedAt?.toUtc().toIso8601String(),
    'purchaseCount': item.purchaseCount,
  };

  ShoppingHistoryCursor _parseCursor(Object input, String groupId) {
    const invalid = FormatException('同じグループのnextHistoryCursorを指定してください。');
    if (input is! String) throw invalid;
    try {
      if (jsonDecode(utf8.decode(base64Url.decode(input)))
          case [String cursorGroupId, String name, String date]
          when cursorGroupId == groupId && name.isNotEmpty) {
        final purchasedAt = DateTime.parse(date);
        if (purchasedAt.isUtc &&
            purchasedAt.year >= 1 &&
            purchasedAt.year <= 9999) {
          return ShoppingHistoryCursor.position(
            name: name,
            purchasedAt: purchasedAt,
          );
        }
      }
    } on FormatException {
      throw invalid;
    }
    throw invalid;
  }
}
