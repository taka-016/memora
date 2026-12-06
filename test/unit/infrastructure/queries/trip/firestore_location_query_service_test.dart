import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:memora/core/models/geographic_bounds.dart';
import 'package:memora/infrastructure/queries/trip/firestore_location_query_service.dart';

import '../member/firestore_member_query_service_test.mocks.dart';

void main() {
  test('開始日が最新の旅行1件から旅程に紐づいていない訪問場所を1件取得する', () async {
    final db = MockFirebaseFirestore();
    final trips = MockCollectionReference<Map<String, dynamic>>();
    final locations = MockCollectionReference<Map<String, dynamic>>();
    final tripQuery = MockQuery<Map<String, dynamic>>();
    final locationQuery = MockQuery<Map<String, dynamic>>();
    final tripSnapshot = MockQuerySnapshot<Map<String, dynamic>>();
    final locationSnapshot = MockQuerySnapshot<Map<String, dynamic>>();
    final trip = MockQueryDocumentSnapshot<Map<String, dynamic>>();
    final location = MockQueryDocumentSnapshot<Map<String, dynamic>>();
    when(db.collection('trip_entries')).thenReturn(trips);
    when(trips.where('groupId', isEqualTo: 'g')).thenReturn(tripQuery);
    when(tripQuery.orderBy('startDate', descending: true))
        .thenReturn(tripQuery);
    when(tripQuery.limit(1)).thenReturn(tripQuery);
    when(tripQuery.get()).thenAnswer((_) async => tripSnapshot);
    when(tripSnapshot.docs).thenReturn([trip]);
    when(trip.id).thenReturn('trip-1');

    when(db.collection('locations')).thenReturn(locations);
    when(locations.where('groupId', isEqualTo: 'g')).thenReturn(locationQuery);
    when(locationQuery.where('tripId', isEqualTo: 'trip-1'))
        .thenReturn(locationQuery);
    when(locationQuery.limit(1)).thenReturn(locationQuery);
    when(locationQuery.get()).thenAnswer((_) async => locationSnapshot);
    when(locationSnapshot.docs).thenReturn([location]);
    when(location.id).thenReturn('location-1');
    when(location.data()).thenReturn({
      'tripId': 'trip-1',
      'groupId': 'g',
      'latitude': 21.3,
      'longitude': -158.1,
    });

    final result = await FirestoreLocationQueryService(firestore: db)
        .getLatestItineraryLocation('g');

    expect(result?.id, 'location-1');
    verify(tripQuery.limit(1)).called(1);
    verify(locationQuery.limit(1)).called(1);
  });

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
