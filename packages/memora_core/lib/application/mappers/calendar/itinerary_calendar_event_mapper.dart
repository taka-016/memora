import 'package:memora_core/application/dtos/calendar/calendar_event_dto.dart';
import 'package:memora_core/application/dtos/calendar/calendar_itinerary_item_dto.dart';

class ItineraryCalendarEventMapper {
  const ItineraryCalendarEventMapper._();

  static List<CalendarEventDto> toCalendarEvents(
    List<CalendarItineraryItemDto> entries,
  ) => entries.map(toCalendarEvent).toList();

  static CalendarEventDto toCalendarEvent(CalendarItineraryItemDto item) =>
      CalendarEventDto(
        id: item.id,
        groupId: item.groupId,
        labelType: 'group',
        title: item.name,
        startDateTime: item.startDateTime,
        endDateTime: item.endDateTime,
        timeZone: item.startTimeZone,
        endTimeZone: item.endTimeZone,
        memo: item.memo ?? '',
        isAllDay: false,
        source: CalendarEventSource.itinerary,
        tripId: item.tripId,
        itineraryItemId: item.id,
      );
}
