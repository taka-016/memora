import 'dart:convert';

import 'package:memora/infrastructure/mappers/firestore_write_metadata.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cryptography/cryptography.dart';
import 'package:memora/application/dtos/shopping_list_item_dto.dart';
import 'package:memora/application/mappers/shopping_list_item_mapper.dart';
import 'package:memora/application/queries/shopping_list_query_service.dart';
import 'package:memora/domain/entities/shopping_list_item.dart';
import 'package:memora/domain/exceptions/validation_exception.dart';
import 'package:memora/domain/repositories/shopping_list_repository.dart';
import 'package:memora/infrastructure/services/firestore_version_check.dart';
import 'package:memora/infrastructure/shopping_list/shopping_history_paging.dart';

import 'package:memora_core/infrastructure/shopping_list/shopping_list_firestore_mapper.dart';

class FirestoreShoppingListStore
    implements ShoppingListRepository, ShoppingListQueryService {
  FirestoreShoppingListStore(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _items =>
      _firestore.collection(ShoppingListFirestoreMapper.collection);

  Future<String> _documentId(String groupId, String name) async {
    final bytes = utf8.encode(jsonEncode([groupId, name]));
    return base64Url.encode((await Sha256().hash(bytes)).bytes);
  }

  Future<DocumentReference<Map<String, dynamic>>> _reference(
    ShoppingListItem item,
  ) async => _items.doc(await _documentId(item.groupId, item.name));

  Map<String, Object?> _data(ShoppingListItem item) => {
    'id': item.id,
    'groupId': item.groupId,
    'name': item.name,
    'quantity': item.quantity,
    'isListed': item.isListed,
    'purchasedAt': item.purchasedAt == null
        ? null
        : Timestamp.fromDate(item.purchasedAt!),
    ShoppingListFirestoreMapper.firstPurchasedAtField:
        item.firstPurchasedAt == null
        ? null
        : Timestamp.fromDate(item.firstPurchasedAt!),
    'purchaseCount': item.purchaseCount,
    'version': item.version,
  };

  ShoppingListItemDto _dto(Map<String, dynamic> data) {
    const firstPurchasedAtField =
        ShoppingListFirestoreMapper.firstPurchasedAtField;
    return ShoppingListFirestoreMapper.fromFields({
      ...data,
      'purchasedAt': (data['purchasedAt'] as Timestamp?)?.toDate(),
      if (data.containsKey(firstPurchasedAtField))
        firstPurchasedAtField: (data[firstPurchasedAtField] as Timestamp?)
            ?.toDate(),
      'createdAt': (data['createdAt'] as Timestamp?)?.toDate(),
      'updatedAt': (data['updatedAt'] as Timestamp?)?.toDate(),
    });
  }

  @override
  Future<void> add(ShoppingListItem item) async {
    final ref = await _reference(item);
    await _firestore.runTransaction((tx) async {
      final current = (await tx.get(ref)).data();
      if (current == null) {
        tx.set(ref, {..._data(item), ...FirestoreWriteMetadata.forCreate()});
        return;
      }
      final existing = ShoppingListItemMapper.toEntity(_dto(current));
      tx.update(ref, {
        ..._data(existing.register(item.quantity)),
        ...FirestoreWriteMetadata.forUpdate(),
      });
    });
  }

  @override
  Future<void> update(
    ShoppingListItem expected,
    ShoppingListItem replacement,
  ) async {
    final source = await _reference(expected);
    final destination = expected.name == replacement.name
        ? source
        : await _reference(replacement);
    await _firestore.runTransaction((tx) async {
      final current = (await tx.get(source)).data();
      _requireMatch(current, expected);
      if (destination == source) {
        tx.update(source, {
          ..._data(replacement),
          ...FirestoreWriteMetadata.forUpdate(),
        });
      } else {
        if ((await tx.get(destination)).exists) {
          throw ValidationException('同名の品物は登録済みです');
        }
        tx.set(destination, {
          ..._data(replacement),
          ...FirestoreWriteMetadata.forCreate(),
          if (current?['createdAt'] != null) 'createdAt': current!['createdAt'],
        });
        tx.delete(source);
      }
    });
  }

  @override
  Future<void> delete(ShoppingListItem expected) async {
    final ref = await _reference(expected);
    await _firestore.runTransaction((tx) async {
      _requireMatch((await tx.get(ref)).data(), expected);
      tx.delete(ref);
    });
  }

  void _requireMatch(Map<String, dynamic>? current, ShoppingListItem expected) {
    FirestoreVersionCheck.requireMatch(
      current?['id'] == expected.id ? current : null,
      expected.version,
    );
  }

  @override
  Stream<List<ShoppingListItemDto>> watchUnchecked(String groupId) => _items
      .where('groupId', isEqualTo: groupId)
      .where(ShoppingListFirestoreMapper.listedField, isEqualTo: true)
      .snapshots(includeMetadataChanges: true)
      .where((snapshot) => !snapshot.metadata.hasPendingWrites)
      .map((snapshot) {
        final data = snapshot.docs.map((doc) => doc.data()).toList()
          ..sort(ShoppingListFirestoreMapper.compareUnchecked<Timestamp>);
        return data.map(_dto).toList();
      });

  @override
  Future<ShoppingHistoryPage> getHistory(
    String groupId, {
    ShoppingHistoryCursor? after,
  }) async {
    var query = _items
        .where('groupId', isEqualTo: groupId)
        .where(ShoppingListFirestoreMapper.purchasedAtField, isNull: false)
        .orderBy(ShoppingListFirestoreMapper.purchasedAtField, descending: true)
        .orderBy(FieldPath.documentId, descending: true)
        .limit(shoppingHistoryPageSize + 1);
    if (after != null) {
      query = query.startAfter([
        Timestamp.fromDate(after.purchasedAt),
        await _documentId(groupId, after.name),
      ]);
    }
    final snapshot = await query.get();
    return shoppingHistoryPage(
      snapshot.docs.map((doc) => _dto(doc.data())).toList(),
    );
  }
}
