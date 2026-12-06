import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:memora/core/models/geographic_bounds.dart';
import 'package:memora/infrastructure/queries/trip/firestore_location_query_service.dart';

import '../member/firestore_member_query_service_test.mocks.dart';

void main() {
  test('グループと緯度・経度の範囲から訪問場所を直接取得し通信断の結果を区別する', () async {
    final db = MockFirebaseFirestore();
    final locations = MockCollectionReference<Map<String, dynamic>>();
    final query = MockQuery<Map<String, dynamic>>();
    final snapshot = MockQuerySnapshot<Map<String, dynamic>>();
    final metadata = MockSnapshotMetadata();
    when(db.collection('locations')).thenReturn(locations);
    when(locations.where('groupId', isEqualTo: 'g')).thenReturn(query);
    when(query.where('latitude', isGreaterThanOrEqualTo: 35.0))
        .thenReturn(query);
    when(query.where('latitude', isLessThan: 36.0)).thenReturn(query);
    when(query.where('longitude', isGreaterThanOrEqualTo: 139.0))
        .thenReturn(query);
    when(query.where('longitude', isLessThan: 140.0)).thenReturn(query);
    when(query.get()).thenAnswer((_) async => snapshot);
    when(snapshot.docs).thenReturn([]);
    when(snapshot.metadata).thenReturn(metadata);
    when(metadata.isFromCache).thenReturn(true);

    final result = await FirestoreLocationQueryService(firestore: db)
        .getLocationsInArea(
          'g',
          const GeographicBounds(south: 35, north: 36, west: 139, east: 140),
        );

    expect(result.locations, isEmpty);
    expect(result.isComplete, isFalse);
    verifyNever(db.collection('trip_entries'));
    verify(query.get()).called(1);
  });
}
