import 'package:memora/application/dtos/calendar/calendar_event_dto.dart';

class CalendarItineraryLoadException implements Exception {
  const CalendarItineraryLoadException(this.tripEvents);

  final List<CalendarEventDto> tripEvents;
}
