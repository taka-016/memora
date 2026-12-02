import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:memora/application/dtos/calendar/calendar_itinerary_item_dto.dart';
import 'package:memora/application/models/calendar_event_period.dart';
import 'package:memora/application/queries/calendar/calendar_itinerary_query_service.dart';
import 'package:memora/infrastructure/mappers/firestore_mapper_value_parser.dart';
import 'package:memora/application/dtos/calendar/calendar_event_dto.dart';
import 'package:memora/application/mappers/calendar/itinerary_calendar_event_mapper.dart';
import 'package:memora/infrastructure/services/shared_calendar_cache.dart';
import 'package:memora/application/dtos/trip/trip_entry_dto.dart';
import 'package:memora/infrastructure/mappers/trip/firestore_trip_entry_mapper.dart';

Query<Map<String, dynamic>> firestoreCalendarItineraryQuery(
  FirebaseFirestore firestore,
  String groupId,
  CalendarEventPeriod period,
) {
  var query = firestore
      .collection('itinerary_items')
      .where('groupId', isEqualTo: groupId)
      .where(
        'endDateTime',
        isGreaterThanOrEqualTo: Timestamp.fromDate(period.from),
      );
  if (period.to.isBefore(DateTime.utc(10000))) {
    query = query.where(
      'startDateTime',
      isLessThan: Timestamp.fromDate(period.to),
    );
  }
  return query.orderBy('endDateTime').orderBy('startDateTime');
}

Query<Map<String, dynamic>> firestoreCalendarTripQuery(
  FirebaseFirestore firestore,
  String groupId,
  CalendarEventPeriod period,
) {
  var query = firestore
      .collection('trip_entries')
      .where('groupId', isEqualTo: groupId)
      .where(
        'endDate',
        isGreaterThanOrEqualTo: Timestamp.fromDate(period.from),
      );
  if (period.to.isBefore(DateTime.utc(10000))) {
    query = query.where('startDate', isLessThan: Timestamp.fromDate(period.to));
  }
  return query.orderBy('endDate').orderBy('startDate');
}

class FirestoreCalendarItineraryQueryService
    implements CalendarItineraryQueryService {
  const FirestoreCalendarItineraryQueryService(
    this.firestore, {
    this.options,
    this.cache,
    this.currentOwnerId,
  });

  final FirebaseFirestore firestore;
  final GetOptions? options;
  final SharedCalendarCache? cache;
  final String? Function()? currentOwnerId;

  @override
  Future<List<TripEntryDto>> getCalendarTrips(
    String groupId, {
    required CalendarEventPeriod period,
  }) async {
    final query = firestoreCalendarTripQuery(firestore, groupId, period);
    final snapshot = options == null
        ? await query.get()
        : await query.get(options);
    return _trips(snapshot);
  }

  static List<TripEntryDto> _trips(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) => [
    for (final document in snapshot.docs)
      if (FirestoreMapperValueParser.asDateTime(document.data()['startDate']) !=
              null &&
          FirestoreMapperValueParser.asDateTime(document.data()['endDate']) !=
              null)
        FirestoreTripEntryMapper.fromFirestore(document, fallbackTripYear: 0),
  ];

  Stream<List<CalendarEventDto>> watch(
    String groupId,
    CalendarEventPeriod period,
  ) async* {
    final owner = currentOwnerId?.call();
    var waitingForServer = false;
    if (owner != null && cache != null) {
      final cached = await cache!.loadEvents(owner, groupId, period);
      if (owner != currentOwnerId?.call()) return;
      if (cached != null) {
        waitingForServer = true;
        yield cached;
      }
    }
    await for (final snapshot in firestoreCalendarItineraryQuery(
      firestore,
      groupId,
      period,
    ).snapshots(includeMetadataChanges: true)) {
      if (owner != currentOwnerId?.call()) return;
      final confirmed =
          !snapshot.metadata.isFromCache && !snapshot.metadata.hasPendingWrites;
      if (waitingForServer && !confirmed) continue;
      if (confirmed) waitingForServer = false;
      final events = _items(
        snapshot,
        groupId,
      ).map(ItineraryCalendarEventMapper.toCalendarEvent).toList();
      if (owner != null &&
          cache != null &&
          !snapshot.metadata.isFromCache &&
          !snapshot.metadata.hasPendingWrites) {
        await cache!.saveEvents(owner, groupId, period, events);
      }
      yield events;
    }
  }

  @override
  Future<List<CalendarItineraryItemDto>> getCalendarItineraryItems(
    String groupId, {
    required CalendarEventPeriod period,
  }) async {
    final query = firestoreCalendarItineraryQuery(firestore, groupId, period);
    final snapshot = options == null
        ? await query.get()
        : await query.get(options);
    return _items(snapshot, groupId);
  }

  static List<CalendarItineraryItemDto> _items(
    QuerySnapshot<Map<String, dynamic>> snapshot,
    String groupId,
  ) => [
    for (final document in snapshot.docs)
      if (FirestoreMapperValueParser.asDateTime(
                document.data()['startDateTime'],
              ) !=
              null &&
          FirestoreMapperValueParser.asDateTime(
                document.data()['endDateTime'],
              ) !=
              null)
        _fromFirestore(document, fallbackGroupId: groupId),
  ];

  static CalendarItineraryItemDto _fromFirestore(
    QueryDocumentSnapshot<Map<String, dynamic>> document, {
    required String fallbackGroupId,
  }) {
    final data = document.data();
    return CalendarItineraryItemDto(
      id: document.id,
      groupId: data['groupId'] as String? ?? fallbackGroupId,
      tripId: data['tripId'] as String? ?? '',
      name: data['name'] as String? ?? '',
      startDateTime: FirestoreMapperValueParser.asDateTime(
        data['startDateTime'],
      )!,
      endDateTime: FirestoreMapperValueParser.asDateTime(data['endDateTime'])!,
      memo: data['memo'] as String?,
    );
  }
}
