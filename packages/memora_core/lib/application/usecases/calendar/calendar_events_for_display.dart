import '../../dtos/calendar/calendar_event_dto.dart';
import '../../models/calendar_display_period.dart';
import '../../services/calendar/calendar_recurrence_expander.dart';

class CalendarEventsForDisplay {
  const CalendarEventsForDisplay(this.expander);

  final CalendarRecurrenceExpander expander;

  List<CalendarEventDto> execute(
    Iterable<CalendarEventDto> candidates,
    CalendarDisplayPeriod period,
  ) {
    final events = <String, CalendarEventDto>{};
    for (final event in candidates) {
      final allDay = event.isAllDay;
      final from = allDay ? period.firstDate : period.from;
      final to = allDay ? period.afterLastDate : period.to;
      final occurrences = event.recurrenceRule == null
          ? [event]
          : to.isAfter(from)
          ? expander.expand(event, from, to)
          : const <CalendarEventDto>[];
      for (final occurrence in occurrences.where(period.includes)) {
        events[occurrence.displayId] = occurrence;
      }
    }
    return events.values.toList()
      ..sort((a, b) => a.startDateTime.compareTo(b.startDateTime));
  }
}
