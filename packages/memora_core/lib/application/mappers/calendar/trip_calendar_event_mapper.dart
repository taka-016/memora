import 'package:memora_core/application/dtos/calendar/calendar_event_dto.dart';
import 'package:memora_core/application/dtos/trip/trip_entry_dto.dart';

class TripCalendarEventMapper {
  const TripCalendarEventMapper._();

  static List<CalendarEventDto> toCalendarEvents(List<TripEntryDto> entries) =>
      entries.map(toCalendarEvent).toList();

  static CalendarEventDto toCalendarEvent(TripEntryDto trip) =>
      CalendarEventDto(
        id: trip.id,
        groupId: trip.groupId,
        labelType: 'group',
        title: trip.name ?? '名称未設定',
        startDateTime: DateTime.utc(
          trip.startDate!.year,
          trip.startDate!.month,
          trip.startDate!.day,
        ),
        endDateTime: DateTime.utc(
          trip.endDate!.year,
          trip.endDate!.month,
          trip.endDate!.day + 1,
        ),
        memo: trip.memo ?? '',
        isAllDay: true,
        source: CalendarEventSource.trip,
        tripId: trip.id,
      );
}
