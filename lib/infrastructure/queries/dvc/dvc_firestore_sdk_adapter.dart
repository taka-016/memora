import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:memora_core/application/queries/order_by.dart';
import 'package:memora_core/infrastructure/dvc/dvc_firestore_queries.dart';

Map<String, Object?> decodeDvcFirestoreFields(Map<String, dynamic> data) => {
  for (final entry in data.entries)
    entry.key: switch (entry.value) {
      final Timestamp value => value.toDate().toUtc(),
      final DateTime value => value.toUtc(),
      final value => value,
    },
};

class DvcFirestoreSdkAdapter {
  const DvcFirestoreSdkAdapter(this._firestore);

  final FirebaseFirestore _firestore;

  Future<List<DvcFirestoreDocument>> query(
    String collection,
    Map<String, String> filters,
    List<OrderBy> orderBy,
  ) async {
    Query<Map<String, dynamic>> query = _firestore.collection(collection);
    for (final entry in filters.entries) {
      query = query.where(entry.key, isEqualTo: entry.value);
    }
    for (final order in orderBy) {
      query = query.orderBy(order.field, descending: order.descending);
    }
    return [
      for (final doc in (await query.get()).docs)
        (id: doc.id, fields: decodeDvcFirestoreFields(doc.data())),
    ];
  }
}
