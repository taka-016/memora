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
    String? endTimeZone,
    required CalendarRecurrenceExpander expander,
  }) {
    if (allDay) {
      return (
        start: DateTime.utc(start.year, start.month, start.day),
        end: DateTime.utc(end.year, end.month, end.day + 1),
      );
    }
    return (
      start: _resolve(start, timeZone, expander),
      end: _resolve(end, endTimeZone ?? timeZone, expander),
    );
  }

  static DateTime defaultEnd({
    required DateTime start,
    required Duration duration,
    required String? timeZone,
    required String? endTimeZone,
    required CalendarRecurrenceExpander expander,
  }) {
    final instant = _resolve(start, timeZone, expander).add(duration);
    final zone = endTimeZone ?? timeZone;
    return zone == null ? instant : expander.localTime(instant, zone);
  }

  static DateTime _resolve(
    DateTime value,
    String? zone,
    CalendarRecurrenceExpander expander,
  ) {
    if (zone != null) return expander.resolveTime(value, zone);
    return DateTime(
      value.year,
      value.month,
      value.day,
      value.hour,
      value.minute,
      value.second,
      value.millisecond,
      value.microsecond,
    );
  }
}
