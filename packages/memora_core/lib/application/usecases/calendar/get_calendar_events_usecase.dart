import '../../dtos/calendar/calendar_event_dto.dart';
import '../../models/calendar_display_period.dart';
import '../../services/calendar/calendar_recurrence_expander.dart';

class GetCalendarEventsUsecase {
  const GetCalendarEventsUsecase(this.expander);

  final CalendarRecurrenceExpander expander;

  Future<List<CalendarEventDto>> readForDisplay(
    CalendarDisplayPeriod period, {
    required Future<List<CalendarEventDto>> Function() loadSingle,
    required Future<List<CalendarEventDto>> Function() loadRecurring,
  }) async {
    final candidates = await Future.wait([loadSingle(), loadRecurring()]);
    return selectForDisplay(candidates.expand((events) => events), period);
  }

  List<CalendarEventDto> selectForDisplay(
    Iterable<CalendarEventDto> candidates,
    CalendarDisplayPeriod period,
  ) {
    final events = <String, CalendarEventDto>{};
    for (final event in candidates) {
      final allDay = event.isAllDay;
      final from = allDay
          ? period.firstDate
          : !period.useEventTimeZone || event.timeZone == null
          ? period.from
          : period.firstDate.subtract(const Duration(hours: 14));
      final to = allDay
          ? period.afterLastDate
          : !period.useEventTimeZone || event.timeZone == null
          ? period.to
          : period.afterLastDate.add(const Duration(hours: 12));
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
