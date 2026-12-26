import 'package:flutter_test/flutter_test.dart';
import 'package:memora/application/services/calendar/calendar_event_input_period.dart';
import 'package:memora/application/services/calendar/calendar_recurrence_expander.dart';
import 'package:memora/infrastructure/services/iana_calendar_time_zone.dart';

void main() {
  final expander = CalendarRecurrenceExpander(IanaCalendarTimeZone());

  test('終日と時刻指定の開始日を前後に動かしても期間を維持する', () {
    for (final (period, allDay) in [
      (
        CalendarEventInputPeriod(
          start: DateTime.utc(2026, 10, 2),
          end: DateTime.utc(2026, 10, 5),
        ),
        true,
      ),
      (
        CalendarEventInputPeriod(
          start: DateTime(2026, 10, 2, 9),
          end: DateTime(2026, 10, 4, 23, 59),
        ),
        false,
      ),
    ]) {
      for (final days in [-2, 30]) {
        final offset = Duration(days: days);
        final moved = period.moveStartTo(period.start.add(offset));
        final saved = moved.toStorage(
          allDay: allDay,
          timeZone: null,
          expander: expander,
        );
        final expectedEnd = period.end.add(offset);
        expect(saved.start, period.start.add(offset));
        expect(
          saved.end,
          allDay ? expectedEnd.add(const Duration(days: 1)) : expectedEnd,
        );
      }
    }
  });

  test('終日の入力を夏時間の切り替え日でもUTCの暦日で保存する', () {
    final date = DateTime(2026, 3, 8);
    final saved = CalendarEventInputPeriod(
      start: date,
      end: date,
    ).toStorage(allDay: true, timeZone: 'America/New_York', expander: expander);
    expect(saved.start, DateTime.utc(2026, 3, 8));
    expect(saved.end, DateTime.utc(2026, 3, 9));
    expect(saved.start.isUtc, isTrue);
    expect(saved.end.isUtc, isTrue);
  });

  test('時刻付きの入力は指定されたタイムゾーンで保存する', () {
    final saved =
        CalendarEventInputPeriod(
          start: DateTime(2026, 3, 8, 9),
          end: DateTime(2026, 3, 8, 10),
        ).toStorage(
          allDay: false,
          timeZone: 'America/New_York',
          expander: expander,
        );
    expect(saved.start, DateTime.utc(2026, 3, 8, 13));
    expect(saved.end, DateTime.utc(2026, 3, 8, 14));
  });

  test('開始時刻から既定の所要時間が経過した時刻を終了地域で表示する', () {
    final end = CalendarEventInputPeriod.defaultEnd(
      start: DateTime.utc(2026, 7, 1, 17),
      duration: const Duration(hours: 1),
      timeZone: 'Asia/Tokyo',
      endTimeZone: 'America/Los_Angeles',
      expander: expander,
    );
    expect(end, DateTime.utc(2026, 7, 1, 2));
  });
}
