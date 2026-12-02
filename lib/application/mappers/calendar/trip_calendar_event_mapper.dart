import 'package:memora/application/dtos/calendar/calendar_event_dto.dart';
import 'package:memora/application/dtos/trip/trip_entry_dto.dart';

class TripCalendarEventMapper {
  const TripCalendarEventMapper._();

  static CalendarEventDto toCalendarEvent(TripEntryDto trip) =>
      CalendarEventDto(
        id: trip.id,
        groupId: trip.groupId,
        labelType: 'group',
        title: trip.name ?? '名称未設定',
        startDateTime: trip.startDate!,
        endDateTime: DateTime(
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
