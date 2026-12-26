import 'package:memora_core/application/models/calendar_display_period.dart';
import 'package:equatable/equatable.dart';
import 'package:memora/application/services/calendar/calendar_notification_preferences.dart';

class CalendarEventPeriod extends Equatable {
  const CalendarEventPeriod({required this.from, required this.to});

  factory CalendarEventPeriod.forMonth(DateTime day) => CalendarEventPeriod(
    from: DateTime(day.year, day.month - 1, -6),
    to: DateTime(day.year, day.month + 2, 8),
  );

  factory CalendarEventPeriod.forCalendarMonth(DateTime day) =>
      CalendarEventPeriod(
        from: DateTime(day.year, day.month),
        to: DateTime(day.year, day.month + 1),
      );

  factory CalendarEventPeriod.forQuarter(DateTime day) {
    final firstMonth = ((day.month - 1) ~/ 3) * 3 + 1;
    return CalendarEventPeriod(
      from: DateTime(day.year, firstMonth),
      to: DateTime(day.year, firstMonth + 3),
    );
  }

  factory CalendarEventPeriod.forNotifications(DateTime now) =>
      CalendarEventPeriod(
        from: DateTime(now.year, now.month, now.day),
        to: now.add(
          const Duration(
            days: 28 + 2,
            minutes: MAX_ALL_DAY_CALENDAR_NOTIFICATION_MINUTES,
          ),
        ),
      );

  final DateTime from;
  final DateTime to;

  CalendarDisplayPeriod get display => CalendarDisplayPeriod(
    from: from,
    to: to,
    firstDate: CalendarDisplayPeriod.dateOnly(from),
    afterLastDate: CalendarDisplayPeriod.dateOnly(to),
  );

  DateTime get queryFrom =>
      display.firstDate.subtract(const Duration(hours: 14));
  DateTime get queryTo => display.afterLastDate.add(const Duration(hours: 12));

  @override
  List<Object> get props => [from, to];
}
