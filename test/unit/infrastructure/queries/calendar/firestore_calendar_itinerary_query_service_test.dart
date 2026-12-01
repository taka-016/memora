import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memora/application/models/calendar_event_period.dart';
import 'package:memora/infrastructure/queries/calendar/firestore_calendar_itinerary_query_service.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'firestore_calendar_itinerary_query_service_test.mocks.dart';

@GenerateMocks([
  FirebaseFirestore,
  CollectionReference,
  Query,
  QuerySnapshot,
  QueryDocumentSnapshot,
])
void main() {
  test('グループと期間の重なりで旅程を直接取得し場所詳細は取得しない', () async {
    final firestore = MockFirebaseFirestore();
    final collection = MockCollectionReference<Map<String, dynamic>>();
    final query = MockQuery<Map<String, dynamic>>();
    final snapshot = MockQuerySnapshot<Map<String, dynamic>>();
    final document = MockQueryDocumentSnapshot<Map<String, dynamic>>();
    final missingStart = MockQueryDocumentSnapshot<Map<String, dynamic>>();
    final missingEnd = MockQueryDocumentSnapshot<Map<String, dynamic>>();
    final from = DateTime(2026, 12, 1);
    final to = DateTime(2027, 1, 1);
    when(firestore.collection('itinerary_items')).thenReturn(collection);
    when(collection.where('groupId', isEqualTo: 'group')).thenReturn(query);
    when(
      query.where(
        'endDateTime',
        isGreaterThanOrEqualTo: Timestamp.fromDate(from),
      ),
    ).thenReturn(query);
    when(query.where('startDateTime', isLessThan: Timestamp.fromDate(to)))
        .thenReturn(query);
    when(query.orderBy('endDateTime')).thenReturn(query);
    when(query.orderBy('startDateTime')).thenReturn(query);
    when(query.get()).thenAnswer((_) async => snapshot);
    when(snapshot.docs).thenReturn([document, missingStart, missingEnd]);
    when(missingStart.id).thenReturn('開始未設定');
    when(missingStart.data())
        .thenReturn({'endDateTime': Timestamp.fromDate(DateTime(2026, 12, 2))});
    when(missingEnd.id).thenReturn('終了未設定');
    when(
      missingEnd.data(),
    ).thenReturn({'startDateTime': Timestamp.fromDate(DateTime(2026, 12, 2))});
    when(document.id).thenReturn('item');
    when(document.data()).thenReturn({
      'groupId': 'group',
      'tripId': 'trip',
      'name': '朝食',
      'startDateTime': Timestamp.fromDate(DateTime(2026, 12, 2, 8)),
      'endDateTime': Timestamp.fromDate(DateTime(2026, 12, 2, 9)),
      'locationId': 'location',
    });

    final result = await FirestoreCalendarItineraryQueryService(firestore)
        .getCalendarItineraryItems(
          'group',
          period: CalendarEventPeriod(from: from, to: to),
        );

    expect(result.single.id, 'item');
    expect(result.single.groupId, 'group');
    expect(result.single.tripId, 'trip');
    verifyNever(firestore.collection('locations'));
  });
}
