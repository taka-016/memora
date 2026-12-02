import 'package:memora/application/dtos/calendar/calendar_event_dto.dart';

class CalendarTripLoadException implements Exception {
  const CalendarTripLoadException(this.itineraryEvents);

  final List<CalendarEventDto> itineraryEvents;
}
