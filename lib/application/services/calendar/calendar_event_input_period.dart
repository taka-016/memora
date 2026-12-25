import 'package:memora/application/services/calendar/calendar_recurrence_expander.dart';

class CalendarEventInputPeriod {
  const CalendarEventInputPeriod({required this.start, required this.end});

  final DateTime start;
  final DateTime end;

  CalendarEventInputPeriod moveStartTo(DateTime nextStart) {
    return CalendarEventInputPeriod(
      start: nextStart,
      end: end.add(nextStart.difference(start)),
    );
  }

  ({DateTime start, DateTime end}) toStorage({
    required bool allDay,
    required String? timeZone,
    required CalendarRecurrenceExpander expander,
  }) {
    if (allDay) {
      return (
        start: DateTime.utc(start.year, start.month, start.day),
        end: DateTime.utc(end.year, end.month, end.day + 1),
      );
    }
    if (timeZone == null) {
      DateTime local(DateTime value) => DateTime(
        value.year,
        value.month,
        value.day,
        value.hour,
        value.minute,
        value.second,
        value.millisecond,
        value.microsecond,
      );
      return (start: local(start), end: local(end));
    }
    return (
      start: expander.resolveTime(start, timeZone),
      end: expander.resolveTime(end, timeZone),
    );
  }
}
