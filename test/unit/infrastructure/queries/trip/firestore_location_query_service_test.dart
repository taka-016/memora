import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:memora/application/dtos/trip/location_bounds.dart';
import 'package:memora/infrastructure/queries/trip/firestore_location_query_service.dart';

import '../member/firestore_member_query_service_test.mocks.dart';

void main() {
  test('日付変更線の両側をグループと座標で直接取得する', () async {
    final db = MockFirebaseFirestore();
    final locations = MockCollectionReference<Map<String, dynamic>>();
    final group = MockQuery<Map<String, dynamic>>();
    final east = MockQuery<Map<String, dynamic>>();
    final west = MockQuery<Map<String, dynamic>>();
    when(db.collection('locations')).thenReturn(locations);
    when(locations.where('groupId', isEqualTo: 'g')).thenReturn(group);
    when(group.where('latitude', isGreaterThanOrEqualTo: 10.0))
        .thenReturn(group);
    when(group.where('latitude', isLessThanOrEqualTo: 20.0)).thenReturn(group);
    when(group.where('longitude', isGreaterThanOrEqualTo: 170.0))
        .thenReturn(east);
    when(east.where('longitude', isLessThanOrEqualTo: 180.0)).thenReturn(east);
    when(group.where('longitude', isGreaterThanOrEqualTo: -180.0))
        .thenReturn(west);
    when(west.where('longitude', isLessThanOrEqualTo: -170.0)).thenReturn(west);
    final options = const GetOptions(source: Source.server);
    for (final (query, id, longitude) in [
      (east, 'a', 175),
      (west, 'b', -177),
    ]) {
      final snapshot = MockQuerySnapshot<Map<String, dynamic>>();
      final doc = MockQueryDocumentSnapshot<Map<String, dynamic>>();
      when(query.get(options)).thenAnswer((_) async => snapshot);
      when(snapshot.docs).thenReturn([doc]);
      when(doc.id).thenReturn(id);
      when(doc.data()).thenReturn({
        'groupId': 'g',
        'tripId': 'trip-$id',
        'latitude': 15,
        'longitude': longitude,
      });
    }

    final result = await FirestoreLocationQueryService(firestore: db)
        .getLocationsInBounds(
          'g',
          const LocationBounds(south: 10, north: 20, west: 170, east: -170),
        );

    expect(result.map((location) => location.id), unorderedEquals(['a', 'b']));
    verifyNever(db.collection('trip_entries'));
  });

  test('場所のグループ一覧も所属内の旅行IDごとに取得する', () async {
    final db = MockFirebaseFirestore();
    final parents = MockCollectionReference<Map<String, dynamic>>();
    final children = MockCollectionReference<Map<String, dynamic>>();
    final parentQuery = MockQuery<Map<String, dynamic>>();
    final childQuery = MockQuery<Map<String, dynamic>>();
    final parentSnapshot = MockQuerySnapshot<Map<String, dynamic>>();
    final childSnapshot = MockQuerySnapshot<Map<String, dynamic>>();
    final parent = MockQueryDocumentSnapshot<Map<String, dynamic>>();
    when(db.collection('trip_entries')).thenReturn(parents);
    when(db.collection('locations')).thenReturn(children);
    when(parents.where('groupId', isEqualTo: 'g')).thenReturn(parentQuery);
    when(parentQuery.get()).thenAnswer((_) async => parentSnapshot);
    when(parentSnapshot.docs).thenReturn([parent]);
    when(parent.id).thenReturn('trip');
    when(children.where('groupId', isEqualTo: 'g')).thenReturn(childQuery);
    when(childQuery.where('tripId', isEqualTo: 'trip')).thenReturn(childQuery);
    when(childQuery.get()).thenAnswer((_) async => childSnapshot);
    when(childSnapshot.docs).thenReturn([]);
    expect(
      await FirestoreLocationQueryService(firestore: db)
          .getLocationsByGroupId('g'),
      isEmpty,
    );
    verify(childQuery.where('tripId', isEqualTo: 'trip')).called(1);
  });
}
