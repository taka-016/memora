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
}
