import '../../application/dtos/calendar/calendar_itinerary_item_dto.dart';
import '../../application/dtos/calendar/calendar_event_dto.dart';
import '../../domain/entities/calendar/calendar_event_override.dart';

class CalendarFirestoreMapper {
  static CalendarEventDto fromData(
    String id,
    Map<String, dynamic> data, {
    List<CalendarEventOverride> overrides = const [],
  }) => CalendarEventDto(
    version: data['version'] as int?,
    recurrenceRule: data['recurrenceRule'] as String?,
    timeZone: data['timeZone'] as String?,
    endTimeZone: data['endTimeZone'] as String?,
    overrides: overrides,
    id: id,
    groupId: data['groupId'] as String,
    labelId: data['labelId'] as String? ?? '',
    labelType: data['labelType'] as String,
    memberId: data['memberId'] as String? ?? '',
    notificationMinutesBefore:
        (data['notificationMinutesBefore'] as List? ?? const []).cast<int>(),
    url: data['url'] as String? ?? '',
    memo: data['memo'] as String? ?? '',
    locationName: data['locationName'] as String? ?? '',
    latitude: (data['latitude'] as num?)?.toDouble(),
    longitude: (data['longitude'] as num?)?.toDouble(),
    title: data['title'] as String,
    startDateTime: _date(
      data['startDateTime'] as DateTime,
      data['isAllDay'] as bool,
    ),
    endDateTime: _date(
      data['endDateTime'] as DateTime,
      data['isAllDay'] as bool,
    ),
    isAllDay: data['isAllDay'] as bool,
  );

  static DateTime _date(DateTime value, bool allDay) =>
      allDay ? value.toUtc() : value;
  static CalendarEventDto displayEvent(String id, Map<String, dynamic> data) {
    if (data['recurrenceRule'] == null) return fromData(id, data);
    return fromData(
      id,
      data,
      overrides: [
        for (final overrideId
            in (data['overrideIds'] as List? ?? []).cast<String>())
          if (originalStartFromDocumentId(id, overrideId, isUtc: true)
              case final start?)
            CalendarEventOverride(originalStartDateTime: start),
      ],
    ).copyWith(
      recurrenceEndDateTime: data['recurrenceEndDateTime'] as DateTime?,
    );
  }

  static CalendarItineraryItemDto itineraryItem(
    String id,
    Map<String, dynamic> data,
    String fallbackGroupId,
  ) => CalendarItineraryItemDto(
    id: id,
    groupId: data['groupId'] as String? ?? fallbackGroupId,
    tripId: data['tripId'] as String? ?? '',
    name: data['name'] as String? ?? '',
    startTimeZone: data['startTimeZone'] as String?,
    endTimeZone: data['endTimeZone'] as String?,
    startDateTime: data['startDateTime'] as DateTime,
    endDateTime: data['endDateTime'] as DateTime,
    memo: data['memo'] as String?,
  );

  static DateTime? originalStartFromDocumentId(
    String eventId,
    String documentId, {
    required bool isUtc,
  }) {
    final prefix = '${eventId}_';
    if (!documentId.startsWith(prefix)) return null;
    final micros = int.tryParse(documentId.substring(prefix.length));
    return micros == null
        ? null
        : DateTime.fromMicrosecondsSinceEpoch(micros, isUtc: isUtc);
  }
}
