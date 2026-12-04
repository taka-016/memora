import 'dart:async';
import 'dart:io';

import 'package:memora/application/usecases/calendar/watch_calendar_itinerary_events_usecase.dart';

import 'package:memora/infrastructure/services/shared_calendar_cache.dart';
import 'package:memora/application/dtos/calendar/calendar_event_dto.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memora/application/models/calendar_event_period.dart';
import 'package:memora/infrastructure/queries/calendar/firestore_calendar_itinerary_query_service.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'firestore_calendar_itinerary_query_service_test.mocks.dart';
import '../../../../helpers/test_exception.dart';

@GenerateMocks([
  SnapshotMetadata,
  FirebaseFirestore,
  CollectionReference,
  Query,
  QuerySnapshot,
  QueryDocumentSnapshot,
])
void main() {
  test('旅行の監視が失敗しても旅程の監視結果を表示する', () async {
    final firestore = MockFirebaseFirestore();
    final tripCollection = MockCollectionReference<Map<String, dynamic>>();
    final tripQuery = MockQuery<Map<String, dynamic>>();
    final itemCollection = MockCollectionReference<Map<String, dynamic>>();
    final itemQuery = MockQuery<Map<String, dynamic>>();
    final itemSnapshot = MockQuerySnapshot<Map<String, dynamic>>();
    final itemDoc = MockQueryDocumentSnapshot<Map<String, dynamic>>();
    final metadata = MockSnapshotMetadata();
    final trips = StreamController<QuerySnapshot<Map<String, dynamic>>>();
    final items = StreamController<QuerySnapshot<Map<String, dynamic>>>();
    final period = CalendarEventPeriod.forCalendarMonth(DateTime(2026, 12));
    when(firestore.collection('trip_entries')).thenReturn(tripCollection);
    when(tripCollection.where('groupId', isEqualTo: 'g')).thenReturn(tripQuery);
    when(
      tripQuery.where(
        'endDate',
        isGreaterThanOrEqualTo: Timestamp.fromDate(period.from),
      ),
    ).thenReturn(tripQuery);
    when(
      tripQuery.where('startDate', isLessThan: Timestamp.fromDate(period.to)),
    ).thenReturn(tripQuery);
    when(tripQuery.orderBy('endDate')).thenReturn(tripQuery);
    when(tripQuery.orderBy('startDate')).thenReturn(tripQuery);
    when(tripQuery.snapshots(includeMetadataChanges: true))
        .thenAnswer((_) => trips.stream);
    when(firestore.collection('itinerary_items')).thenReturn(itemCollection);
    when(itemCollection.where('groupId', isEqualTo: 'g')).thenReturn(itemQuery);
    when(
      itemQuery.where(
        'endDateTime',
        isGreaterThanOrEqualTo: Timestamp.fromDate(period.from),
      ),
    ).thenReturn(itemQuery);
    when(
      itemQuery.where(
        'startDateTime',
        isLessThan: Timestamp.fromDate(period.to),
      ),
    ).thenReturn(itemQuery);
    when(itemQuery.orderBy('endDateTime')).thenReturn(itemQuery);
    when(itemQuery.orderBy('startDateTime')).thenReturn(itemQuery);
    when(itemQuery.snapshots(includeMetadataChanges: true))
        .thenAnswer((_) => items.stream);
    when(itemSnapshot.docs).thenReturn([itemDoc]);
    when(itemSnapshot.metadata).thenReturn(metadata);
    when(metadata.isFromCache).thenReturn(false);
    when(metadata.hasPendingWrites).thenReturn(false);
    when(itemDoc.id).thenReturn('item');
    when(itemDoc.data()).thenReturn({
      'groupId': 'g',
      'tripId': 'trip',
      'name': '朝食',
      'startDateTime': Timestamp.fromDate(DateTime(2026, 12, 2, 8)),
      'endDateTime': Timestamp.fromDate(DateTime(2026, 12, 2, 9)),
    });
    final received = Completer<List<CalendarEventDto>>();
    final errors = <Object>[];
    final failed = Completer<void>();
    final subscription =
        WatchCalendarItineraryEventsUsecase(
              FirestoreCalendarItineraryQueryService(firestore),
            )
            .execute('g', period: period)
            .listen(
              (events) {
                if (!received.isCompleted) received.complete(events);
              },
              onError: (Object error) {
                errors.add(error);
                failed.complete();
              },
            );
    addTearDown(() async {
      await subscription.cancel();
      await items.close();
      await trips.close();
    });
    await Future<void>(() {});
    items.add(itemSnapshot);
    trips.addError(TestException('旅行の取得に失敗'));
    final result = await received.future;
    await failed.future;
    expect(result.single.source, CalendarEventSource.itinerary);
    expect(errors, hasLength(1));
  });

  test('旅行の監視結果を旅程とともにカレンダーへ流す', () async {
    final firestore = MockFirebaseFirestore();
    final tripCollection = MockCollectionReference<Map<String, dynamic>>();
    final tripQuery = MockQuery<Map<String, dynamic>>();
    final itemCollection = MockCollectionReference<Map<String, dynamic>>();
    final itemQuery = MockQuery<Map<String, dynamic>>();
    final tripSnapshot = MockQuerySnapshot<Map<String, dynamic>>();
    final itemSnapshot = MockQuerySnapshot<Map<String, dynamic>>();
    final tripDoc = MockQueryDocumentSnapshot<Map<String, dynamic>>();
    final metadata = MockSnapshotMetadata();
    final trips = StreamController<QuerySnapshot<Map<String, dynamic>>>();
    final items = StreamController<QuerySnapshot<Map<String, dynamic>>>();
    final period = CalendarEventPeriod.forCalendarMonth(DateTime(2026, 12));
    when(firestore.collection('trip_entries')).thenReturn(tripCollection);
    when(tripCollection.where('groupId', isEqualTo: 'g')).thenReturn(tripQuery);
    when(
      tripQuery.where(
        'endDate',
        isGreaterThanOrEqualTo: Timestamp.fromDate(period.from),
      ),
    ).thenReturn(tripQuery);
    when(
      tripQuery.where('startDate', isLessThan: Timestamp.fromDate(period.to)),
    ).thenReturn(tripQuery);
    when(tripQuery.orderBy('endDate')).thenReturn(tripQuery);
    when(tripQuery.orderBy('startDate')).thenReturn(tripQuery);
    when(tripQuery.snapshots(includeMetadataChanges: true))
        .thenAnswer((_) => trips.stream);
    when(firestore.collection('itinerary_items')).thenReturn(itemCollection);
    when(itemCollection.where('groupId', isEqualTo: 'g')).thenReturn(itemQuery);
    when(
      itemQuery.where(
        'endDateTime',
        isGreaterThanOrEqualTo: Timestamp.fromDate(period.from),
      ),
    ).thenReturn(itemQuery);
    when(
      itemQuery.where(
        'startDateTime',
        isLessThan: Timestamp.fromDate(period.to),
      ),
    ).thenReturn(itemQuery);
    when(itemQuery.orderBy('endDateTime')).thenReturn(itemQuery);
    when(itemQuery.orderBy('startDateTime')).thenReturn(itemQuery);
    when(itemQuery.snapshots(includeMetadataChanges: true))
        .thenAnswer((_) => items.stream);
    when(tripSnapshot.docs).thenReturn([tripDoc]);
    when(itemSnapshot.docs).thenReturn([]);
    when(tripSnapshot.metadata).thenReturn(metadata);
    when(itemSnapshot.metadata).thenReturn(metadata);
    when(metadata.isFromCache).thenReturn(false);
    when(metadata.hasPendingWrites).thenReturn(false);
    when(tripDoc.id).thenReturn('trip');
    when(tripDoc.data()).thenReturn({
      'groupId': 'g',
      'year': 2026,
      'name': '旅行',
      'startDate': Timestamp.fromDate(DateTime(2026, 12, 2)),
      'endDate': Timestamp.fromDate(DateTime(2026, 12, 3)),
    });
    final seen = <List<CalendarEventDto>>[];
    final received = Completer<void>();
    final subscription =
        WatchCalendarItineraryEventsUsecase(
          FirestoreCalendarItineraryQueryService(firestore),
        ).execute('g', period: period).listen((events) {
          seen.add(events);
          if (!received.isCompleted) received.complete();
        });
    addTearDown(() async {
      await subscription.cancel();
      await trips.close();
      await items.close();
    });
    await Future<void>(() {});
    items.add(itemSnapshot);
    trips.add(tripSnapshot);
    await received.future;
    expect(seen.single.single.source, CalendarEventSource.trip);
    expect(seen.single.single.title, '旅行');
  });

  test('共有キャッシュを古いSDKキャッシュで上書きせずサーバー確認を待つ', () async {
    final directory = await Directory.systemTemp.createTemp('itinerary-watch-');
    addTearDown(() => directory.delete(recursive: true));
    final cache = SharedCalendarCache(directory: () async => directory);
    final period = CalendarEventPeriod.forCalendarMonth(DateTime(2026, 12));
    final event = CalendarEventDto(
      id: 'new',
      groupId: 'g',
      title: '追加済み',
      startDateTime: DateTime(2026, 12, 2, 8),
      endDateTime: DateTime(2026, 12, 2, 9),
      isAllDay: false,
    );
    await cache.saveEvents('owner', 'g', period, [event]);
    final firestore = MockFirebaseFirestore();
    final collection = MockCollectionReference<Map<String, dynamic>>();
    final query = MockQuery<Map<String, dynamic>>();
    final snapshot = MockQuerySnapshot<Map<String, dynamic>>();
    final metadata = MockSnapshotMetadata();
    final source = StreamController<QuerySnapshot<Map<String, dynamic>>>();
    final tripCollection = MockCollectionReference<Map<String, dynamic>>();
    final tripQuery = MockQuery<Map<String, dynamic>>();
    final tripSource = StreamController<QuerySnapshot<Map<String, dynamic>>>();
    when(firestore.collection('trip_entries')).thenReturn(tripCollection);
    when(tripCollection.where('groupId', isEqualTo: 'g')).thenReturn(tripQuery);
    when(
      tripQuery.where(
        'endDate',
        isGreaterThanOrEqualTo: Timestamp.fromDate(period.from),
      ),
    ).thenReturn(tripQuery);
    when(
      tripQuery.where('startDate', isLessThan: Timestamp.fromDate(period.to)),
    ).thenReturn(tripQuery);
    when(tripQuery.orderBy('endDate')).thenReturn(tripQuery);
    when(tripQuery.orderBy('startDate')).thenReturn(tripQuery);
    when(tripQuery.snapshots(includeMetadataChanges: true))
        .thenAnswer((_) => tripSource.stream);
    when(firestore.collection('itinerary_items')).thenReturn(collection);
    when(collection.where('groupId', isEqualTo: 'g')).thenReturn(query);
    when(
      query.where(
        'endDateTime',
        isGreaterThanOrEqualTo: Timestamp.fromDate(period.from),
      ),
    ).thenReturn(query);
    when(
      query.where('startDateTime', isLessThan: Timestamp.fromDate(period.to)),
    ).thenReturn(query);
    when(query.orderBy('endDateTime')).thenReturn(query);
    when(query.orderBy('startDateTime')).thenReturn(query);
    when(query.snapshots(includeMetadataChanges: true))
        .thenAnswer((_) => source.stream);
    when(snapshot.docs).thenReturn([]);
    when(snapshot.metadata).thenReturn(metadata);
    when(metadata.isFromCache).thenReturn(true);
    when(metadata.hasPendingWrites).thenReturn(false);
    final seen = <List<CalendarEventDto>>[];
    final first = Completer<void>();
    final confirmed = Completer<void>();
    final subscription =
        WatchCalendarItineraryEventsUsecase(
          FirestoreCalendarItineraryQueryService(firestore),
          cache: cache,
          currentOwnerId: () => 'owner',
        ).execute('g', period: period).listen((events) {
          seen.add(events);
          if (!first.isCompleted) {
            first.complete();
          } else if (!confirmed.isCompleted) {
            confirmed.complete();
          }
        });
    addTearDown(() async {
      await subscription.cancel();
      await source.close();
      await tripSource.close();
    });
    await first.future;
    await Future<void>(() {});
    source.add(snapshot);
    tripSource.add(snapshot);
    await Future<void>(() {});
    expect(seen, [
      [event],
    ]);
    when(metadata.isFromCache).thenReturn(false);
    source.add(snapshot);
    tripSource.add(snapshot);
    await confirmed.future;
    expect(seen, [
      [event],
      <CalendarEventDto>[],
    ]);
  });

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
