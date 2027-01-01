import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memora/domain/entities/shopping_list_item.dart';
import 'package:memora/infrastructure/shopping_list/firestore_shopping_list_store.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'firestore_shopping_list_test.mocks.dart';

@GenerateNiceMocks([
  MockSpec<FirebaseFirestore>(),
  MockSpec<CollectionReference<Map<String, dynamic>>>(),
  MockSpec<Query<Map<String, dynamic>>>(),
  MockSpec<QuerySnapshot<Map<String, dynamic>>>(),
  MockSpec<QueryDocumentSnapshot<Map<String, dynamic>>>(),
  MockSpec<SnapshotMetadata>(),
  MockSpec<DocumentReference<Map<String, dynamic>>>(),
  MockSpec<DocumentSnapshot<Map<String, dynamic>>>(),
  MockSpec<Transaction>(),
])
void main() {
  late MockFirebaseFirestore firestore;
  late MockCollectionReference collection;
  late FirestoreShoppingListStore store;

  setUp(() {
    firestore = MockFirebaseFirestore();
    collection = MockCollectionReference();
    when(firestore.collection('shopping_list_items')).thenReturn(collection);
    store = FirestoreShoppingListStore(firestore);
  });

  test('未チェックの品物は更新日時の古い順で、日時なしは先頭、同日時はID順に表示する', () async {
    final query = MockQuery();
    final snapshot = MockQuerySnapshot();
    final metadata = MockSnapshotMetadata();
    when(collection.where('groupId', isEqualTo: 'group')).thenReturn(query);
    when(query.where('isListed', isEqualTo: true)).thenReturn(query);
    when(query.snapshots(includeMetadataChanges: true))
        .thenAnswer((_) => Stream.value(snapshot));
    when(snapshot.metadata).thenReturn(metadata);
    when(metadata.hasPendingWrites).thenReturn(false);
    final date = DateTime.utc(2026, 11, 29);
    final records = [
      ('new', 'あ', date.add(const Duration(hours: 1))),
      ('old-b', 'い', date),
      ('legacy', 'う', null),
      ('old-a', 'え', date),
    ];
    final docs = [
      for (final (id, name, updatedAt) in records)
        (() {
          final doc = MockQueryDocumentSnapshot();
          when(doc.data()).thenReturn({
            'id': id,
            'groupId': 'group',
            'name': name,
            'quantity': '',
            'isListed': true,
            'purchasedAt': null,
            'version': 1,
            if (updatedAt != null) 'updatedAt': Timestamp.fromDate(updatedAt),
          });
          return doc;
        })(),
    ];
    when(snapshot.docs).thenReturn(docs);
    expect((await store.watchUnchecked('group').first).map((item) => item.id), [
      'legacy',
      'old-a',
      'old-b',
      'new',
    ]);
  });

  test('購入完了・再登録・取り消しで初回購入日時と購入回数を保存する', () async {
    final reference = MockDocumentReference();
    final snapshot = MockDocumentSnapshot();
    final transaction = MockTransaction();
    when(collection.doc(any)).thenReturn(reference);
    when(transaction.get(reference)).thenAnswer((_) async => snapshot);
    Future<Null> run(Invocation invocation) async {
      final action =
          invocation.positionalArguments.single
              as Future<dynamic> Function(Transaction);
      await action(transaction);
      return null;
    }

    when(firestore.runTransaction<void>(any)).thenAnswer(run);
    when(firestore.runTransaction<Null>(any)).thenAnswer(run);
    final item = ShoppingListItem(id: 'item', groupId: 'group', name: '牛乳');
    when(snapshot.data()).thenReturn(null);
    await store.add(item);
    final created =
        verify(transaction.set(reference, captureAny)).captured.single as Map;
    expect(created['updatedAt'], FieldValue.serverTimestamp());
    expect(created['purchaseCount'], 0);
    expect(created['firstPurchasedAt'], null);

    final checked = item.check(DateTime.utc(2026, 11, 29));
    when(snapshot.data()).thenReturn({...created, 'version': item.version});
    await store.update(item, checked);
    final updated =
        verify(transaction.update(reference, captureAny)).captured.single
            as Map;
    expect(updated['updatedAt'], FieldValue.serverTimestamp());
    expect(updated['purchaseCount'], 1);
    expect(
      updated['firstPurchasedAt'],
      Timestamp.fromDate(DateTime.utc(2026, 11, 29)),
    );

    when(snapshot.data()).thenReturn({
      ...updated.cast<String, dynamic>(),
      'updatedAt': Timestamp.fromDate(DateTime.utc(2026, 11, 29)),
    });
    await store.add(item);
    final registered =
        verify(transaction.update(reference, captureAny)).captured.single
            as Map;
    expect(registered['updatedAt'], FieldValue.serverTimestamp());
    expect(registered['purchaseCount'], 1);
    expect(
      registered['firstPurchasedAt'],
      Timestamp.fromDate(DateTime.utc(2026, 11, 29)),
    );

    final relisted = checked.register('');
    when(snapshot.data()).thenReturn({
      ...registered.cast<String, dynamic>(),
      'updatedAt': Timestamp.fromDate(DateTime.utc(2026, 11, 29)),
    });
    final checkedAgain = relisted.check(DateTime.utc(2026, 11, 30));
    await store.update(relisted, checkedAgain);
    final purchasedAgain =
        verify(transaction.update(reference, captureAny)).captured.single
            as Map;
    expect(purchasedAgain['purchaseCount'], 2);
    expect(
      purchasedAgain['firstPurchasedAt'],
      Timestamp.fromDate(DateTime.utc(2026, 11, 29)),
    );

    when(snapshot.data()).thenReturn({
      ...purchasedAgain.cast<String, dynamic>(),
      'updatedAt': Timestamp.fromDate(DateTime.utc(2026, 11, 29)),
    });
    await store.update(
      checkedAgain,
      checkedAgain.undoCheck(checked.purchasedAt),
    );
    final undone =
        verify(transaction.update(reference, captureAny)).captured.single
            as Map;
    expect(undone['purchaseCount'], 1);
    expect(
      undone['firstPurchasedAt'],
      Timestamp.fromDate(DateTime.utc(2026, 11, 29)),
    );
  });
}
