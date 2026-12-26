import 'package:memora/application/mappers/calendar/calendar_event_mapper.dart';
import 'package:memora/infrastructure/mappers/calendar/firestore_calendar_event_mapper.dart';
import 'package:memora/infrastructure/mappers/calendar/sqlite_calendar_event_mapper.dart';
import 'package:memora/application/services/calendar/calendar_event_input_period.dart';
import 'package:memora/application/services/calendar/calendar_recurrence_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:memora/application/dtos/calendar/calendar_event_dto.dart';
import 'package:memora/application/models/calendar_event_period.dart';
import 'package:memora/application/services/calendar/calendar_recurrence_expander.dart';
import 'package:memora/application/services/calendar/calendar_notification_planner.dart';
import 'package:memora/application/services/calendar/calendar_notification_preferences.dart';
import 'package:memora/infrastructure/services/iana_calendar_time_zone.dart';
import 'package:memora/presentation/features/calendar/calendar_event_details.dart';
import 'package:memora/presentation/features/trip/itinerary_item_edit_form.dart';

void main() {
  final expander = CalendarRecurrenceExpander(IanaCalendarTimeZone());
  final event = CalendarEventDto(
    id: 'e',
    groupId: 'g',
    title: '予定',
    labelType: 'group',
    startDateTime: DateTime.utc(2026, 3, 31, 15),
    endDateTime: DateTime.utc(2026, 3, 31, 16),
    isAllDay: false,
    timeZone: 'Asia/Tokyo',
    notificationMinutesBefore: const [30],
  );
  test('日本時間の月初に表示し前月から除外する', () {
    expect(calendarPeriodText(event), '2026/4/1 00:00 〜 2026/4/1 01:00');
    expect(
      CalendarEventPeriod.forCalendarMonth(DateTime(2026, 4)).display
          .includes(event),
      isTrue,
    );
    expect(
      CalendarEventPeriod.forCalendarMonth(DateTime(2026, 3)).display
          .includes(event),
      isFalse,
    );
  });
  test('通知は発生時刻を基準に予約し日本時間で表示する', () {
    final request = CalendarNotificationPlanner(expander)
        .plan(
          [event],
          DateTime.utc(2026, 3, 30),
          const CalendarNotificationPreferences(),
        )
        .single;
    expect(request.at.toUtc(), DateTime.utc(2026, 3, 31, 14, 30));
    expect(request.startDateTime.day, 1);
    expect(request.startDateTime.hour, 0);
  });
  test('東京17時出発と同日ロサンゼルス10時到着を実時刻順で保存する', () {
    final result = buildItineraryItemFromInput(
      id: 'i',
      tripId: 't',
      nameInput: '飛行機',
      memoInput: '',
      startDate: DateTime(2026, 7, 1),
      startTime: const TimeOfDay(hour: 17, minute: 0),
      endDate: DateTime(2026, 7, 1),
      endTime: const TimeOfDay(hour: 10, minute: 0),
      startTimeZone: 'Asia/Tokyo',
      endTimeZone: 'America/Los_Angeles',
    );
    expect(result.item!.startDateTime!.toUtc(), DateTime.utc(2026, 7, 1, 8));
    expect(result.item!.endDateTime!.toUtc(), DateTime.utc(2026, 7, 1, 17));
  });

  test('地域指定を解除すると表示していた時刻を端末の時刻として保存する', () {
    final input = CalendarEventInputPeriod(
      start: DateTime.utc(2026, 7, 1, 10),
      end: DateTime.utc(2026, 7, 1, 11),
    );
    final saved = input.toStorage(
      allDay: false,
      timeZone: null,
      expander: expander,
    );
    expect(saved.start, DateTime(2026, 7, 1, 10));
    expect(saved.end, DateTime(2026, 7, 1, 11));
  });
  test('繰り返しの地域だけ変更しても現地の最終日を維持する', () {
    final series = event.copyWith(
      recurrenceRule: 'FREQ=DAILY;UNTIL=20260710T145959Z',
    );
    final settings = CalendarRecurrenceSettings(
      frequency: 'DAILY',
      until: DateTime.utc(2026, 7, 10),
    );
    expect(
      settings.toEventInputRule(
        start: DateTime.utc(2026, 7, 1, 17),
        allDay: false,
        zone: 'America/Los_Angeles',
        expander: expander,
        event: series,
        series: series,
        recurrenceEdited: false,
        occurrenceOnly: false,
      ),
      'FREQ=DAILY;UNTIL=20260711T065959Z',
    );
  });
  test('旅程の日付だけを入力すると指定地域の午前0時を保存する', () {
    final result = buildItineraryItemFromInput(
      id: 'i',
      tripId: 't',
      nameInput: '移動',
      memoInput: '',
      startDate: DateTime(2026, 7, 1),
      startTime: null,
      endDate: null,
      endTime: null,
      startTimeZone: 'America/Los_Angeles',
    );
    expect(result.item!.startDateTime!.toUtc(), DateTime.utc(2026, 7, 1, 7));
  });

  test('予定の開始と終了の地域をそれぞれ保存し再取得する', () {
    final input = CalendarEventInputPeriod(
      start: DateTime.utc(2026, 7, 1, 17),
      end: DateTime.utc(2026, 7, 1, 10),
    );
    final period = input.toStorage(
      allDay: false,
      timeZone: 'Asia/Tokyo',
      endTimeZone: 'America/Los_Angeles',
      expander: expander,
    );
    expect(period.start, DateTime.utc(2026, 7, 1, 8));
    expect(period.end, DateTime.utc(2026, 7, 1, 17));
    final value = CalendarEventMapper.toEntity(
      event.copyWith(
        startDateTime: period.start,
        endDateTime: period.end,
        endTimeZone: 'America/Los_Angeles',
      ),
    );
    for (final saved in [
      FirestoreCalendarEventMapper.fromData(
        value.id,
        FirestoreCalendarEventMapper.toFirestore(value),
      ),
      SqliteCalendarEventMapper.fromRow(SqliteCalendarEventMapper.toRow(value)),
    ]) {
      expect(calendarPeriodText(saved), '2026/7/1 17:00 〜 2026/7/1 10:00');
    }
  });
}
