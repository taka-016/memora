import 'package:memora/application/mappers/calendar/itinerary_calendar_event_mapper.dart';
import 'package:memora_core/infrastructure/calendar/calendar_firestore_mapper.dart';
import 'package:memora_core/infrastructure/calendar/calendar_firestore_query.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:memora/application/dtos/calendar/calendar_itinerary_item_dto.dart';
import 'package:memora/application/models/calendar_event_period.dart';
import 'package:memora/application/queries/calendar/calendar_itinerary_query_service.dart';
import 'package:memora/application/queries/calendar/calendar_itinerary_watch_query_service.dart';
import 'package:memora/infrastructure/mappers/firestore_mapper_value_parser.dart';
import 'package:memora/application/dtos/trip/trip_entry_dto.dart';
import 'package:memora/infrastructure/mappers/trip/firestore_trip_entry_mapper.dart';

Query<Map<String, dynamic>> firestoreCalendarItineraryQuery(
  FirebaseFirestore firestore,
  String groupId,
  CalendarEventPeriod period,
) => _calendarQuery(
  firestore,
  groupId,
  period,
  CalendarFirestoreQuery.itinerary,
);

Query<Map<String, dynamic>> firestoreCalendarTripQuery(
  FirebaseFirestore firestore,
  String groupId,
  CalendarEventPeriod period,
) => _calendarQuery(firestore, groupId, period, CalendarFirestoreQuery.trips);

Query<Map<String, dynamic>> _calendarQuery(
  FirebaseFirestore firestore,
  String groupId,
  CalendarEventPeriod period,
  CalendarFirestoreQuery fields,
) {
  if (fields == CalendarFirestoreQuery.trips) {
    return firestore
        .collection(fields.collection)
        .where('groupId', isEqualTo: groupId)
        .where(
          fields.endField,
          isGreaterThanOrEqualTo: FirestoreMapperValueParser.dateString(
            period.from,
          ),
        )
        .where(
          fields.startField,
          isLessThan: FirestoreMapperValueParser.dateString(period.to),
        )
        .orderBy(fields.endField)
        .orderBy(fields.startField);
  }
  var query = firestore
      .collection(fields.collection)
      .where('groupId', isEqualTo: groupId)
      .where(
        fields.endField,
        isGreaterThanOrEqualTo: Timestamp.fromDate(
          period.queryFrom.isBefore(DateTime.utc(1))
              ? DateTime.utc(1)
              : period.queryFrom,
        ),
      );
  if (period.queryTo.isBefore(DateTime.utc(10000))) {
    query = query.where(
      fields.startField,
      isLessThan: Timestamp.fromDate(period.queryTo),
    );
  }
  return query.orderBy(fields.endField).orderBy(fields.startField);
}

class FirestoreCalendarItineraryQueryService
    implements
        CalendarItineraryQueryService,
        CalendarItineraryWatchQueryService {
  const FirestoreCalendarItineraryQueryService(this.firestore, {this.options});

  final FirebaseFirestore firestore;
  final GetOptions? options;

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
      if (FirestoreMapperValueParser.asDate(document.data()['startDate']) !=
              null &&
          FirestoreMapperValueParser.asDate(document.data()['endDate']) != null)
        FirestoreTripEntryMapper.fromFirestore(document, fallbackTripYear: 0),
  ];

  @override
  Stream<CalendarItinerarySnapshot<TripEntryDto>> watchCalendarTrips(
    String groupId, {
    required CalendarEventPeriod period,
  }) => _watchSnapshots(
    firestoreCalendarTripQuery(firestore, groupId, period),
    _trips,
  );

  @override
  Stream<CalendarItinerarySnapshot<CalendarItineraryItemDto>>
  watchCalendarItineraryItems(
    String groupId, {
    required CalendarEventPeriod period,
  }) => _watchSnapshots(
    firestoreCalendarItineraryQuery(firestore, groupId, period),
    (snapshot) => _items(snapshot, groupId, period),
  );

  Stream<CalendarItinerarySnapshot<T>> _watchSnapshots<T>(
    Query<Map<String, dynamic>> query,
    List<T> Function(QuerySnapshot<Map<String, dynamic>>) readData,
  ) => query
      .snapshots(includeMetadataChanges: true)
      .map(
        (snapshot) => (
          data: readData(snapshot),
          isConfirmed:
              !snapshot.metadata.isFromCache &&
              !snapshot.metadata.hasPendingWrites,
        ),
      );

  @override
  Future<List<CalendarItineraryItemDto>> getCalendarItineraryItems(
    String groupId, {
    required CalendarEventPeriod period,
  }) async {
    final query = firestoreCalendarItineraryQuery(firestore, groupId, period);
    final snapshot = options == null
        ? await query.get()
        : await query.get(options);
    return _items(snapshot, groupId, period);
  }

  static List<CalendarItineraryItemDto> _items(
    QuerySnapshot<Map<String, dynamic>> snapshot,
    String groupId,
    CalendarEventPeriod period,
  ) =>
      [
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
          ]
          .where(
            (item) => period.display.includes(
              ItineraryCalendarEventMapper.toCalendarEvent(item),
            ),
          )
          .toList();

  static CalendarItineraryItemDto _fromFirestore(
    QueryDocumentSnapshot<Map<String, dynamic>> document, {
    required String fallbackGroupId,
  }) {
    final data = document.data();
    return CalendarFirestoreMapper.itineraryItem(document.id, {
      ...data,
      'startDateTime': FirestoreMapperValueParser.asDateTime(
        data['startDateTime'],
      ),
      'endDateTime': FirestoreMapperValueParser.asDateTime(data['endDateTime']),
    }, fallbackGroupId);
  }
}
