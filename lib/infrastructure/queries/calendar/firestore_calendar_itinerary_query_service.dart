import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:memora/application/dtos/calendar/calendar_itinerary_item_dto.dart';
import 'package:memora/application/models/calendar_event_period.dart';
import 'package:memora/application/queries/calendar/calendar_itinerary_query_service.dart';
import 'package:memora/infrastructure/mappers/firestore_mapper_value_parser.dart';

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

class FirestoreCalendarItineraryQueryService
    implements CalendarItineraryQueryService {
  const FirestoreCalendarItineraryQueryService(this.firestore, {this.options});

  final FirebaseFirestore firestore;
  final GetOptions? options;

  @override
  Future<List<CalendarItineraryItemDto>> getCalendarItineraryItems(
    String groupId, {
    required CalendarEventPeriod period,
  }) async {
    final query = firestoreCalendarItineraryQuery(firestore, groupId, period);
    final snapshot = options == null
        ? await query.get()
        : await query.get(options);
    return [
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
  }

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
