import '../dtos/calendar/calendar_event_dto.dart';

class CalendarDisplayPeriod {
  const CalendarDisplayPeriod({
    this.useEventTimeZone = true,
    required this.from,
    required this.to,
    required this.firstDate,
    required this.afterLastDate,
  });

  final bool useEventTimeZone;
  final DateTime from;
  final DateTime to;
  final DateTime firstDate;
  final DateTime afterLastDate;

  DateTime get queryFrom => from.isBefore(firstDate) ? from : firstDate;
  DateTime get queryTo => to.isAfter(afterLastDate) ? to : afterLastDate;

  bool includes(CalendarEventDto event) {
    if (useEventTimeZone &&
        !event.isAllDay &&
        (event.timeZone != null || event.endTimeZone != null)) {
      final first = dateOnly(event.displayStart);
      final wall = event.displayEnd;
      final end = DateTime.utc(
        wall.year,
        wall.month,
        wall.day,
        wall.hour,
        wall.minute,
        wall.second,
        wall.millisecond,
        wall.microsecond,
      );
      final last = dateOnly(end);
      if (last.isBefore(first)) {
        return [
          first,
          last,
        ].any((day) => !day.isBefore(firstDate) && day.isBefore(afterLastDate));
      }
      return first.isBefore(afterLastDate) &&
          (end.isAfter(firstDate) || first == firstDate);
    }
    final start = event.startDateTime;
    final end = event.endDateTime;
    final lower = event.isAllDay ? firstDate : from;
    final upper = event.isAllDay ? afterLastDate : to;
    if (!lower.isBefore(upper)) return false;
    if (event.isAllDay) {
      return dateOnly(start).isBefore(upper) && dateOnly(end).isAfter(lower);
    }
    return start.isBefore(upper) &&
        (end.isAfter(lower) ||
            (start.isAtSameMomentAs(end) && !start.isBefore(lower)));
  }

  static DateTime dateOnly(DateTime value) =>
      DateTime.utc(value.year, value.month, value.day);
}
