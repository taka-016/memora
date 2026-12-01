import 'package:flutter_test/flutter_test.dart';
import 'package:memora/application/dtos/calendar/calendar_itinerary_item_dto.dart';
import 'package:memora/application/dtos/calendar/calendar_event_dto.dart';
import 'package:memora/application/mappers/calendar/itinerary_calendar_event_mapper.dart';

void main() {
  test('旅程を正本の識別子と日時を保ったカレンダー表示予定へ変換する', () {
    final itinerary = CalendarItineraryItemDto(
      id: 'shared-id',
      groupId: 'group',
      tripId: 'trip',
      name: '朝食',
      startDateTime: DateTime(2026, 12, 2, 8),
      endDateTime: DateTime(2026, 12, 2, 9),
      memo: 'ホテルで朝食',
    );

    final event = ItineraryCalendarEventMapper.toCalendarEvent(itinerary);

    expect(event.source, CalendarEventSource.itinerary);
    expect(event.id, 'shared-id');
    expect(event.groupId, 'group');
    expect(event.tripId, 'trip');
    expect(event.itineraryItemId, 'shared-id');
    expect(event.title, '朝食');
    expect(event.startDateTime, DateTime(2026, 12, 2, 8));
    expect(event.endDateTime, DateTime(2026, 12, 2, 9));
    expect(event.memo, 'ホテルで朝食');
    expect(event.isAllDay, isFalse);
    expect(event.labelType, 'group');
  });

  test('通常の予定と旅程で同じIDでも表示上の識別子を分ける', () {
    final calendar = CalendarEventDto(
      id: 'shared-id',
      groupId: 'group',
      title: '予定',
      startDateTime: DateTime(2026, 12, 2, 8),
      endDateTime: DateTime(2026, 12, 2, 9),
      isAllDay: false,
    );
    final itinerary = ItineraryCalendarEventMapper.toCalendarEvent(
      CalendarItineraryItemDto(
        id: 'shared-id',
        groupId: 'group',
        tripId: 'trip',
        name: '旅程',
        startDateTime: DateTime(2026, 12, 2, 8),
        endDateTime: DateTime(2026, 12, 2, 9),
      ),
    );

    expect(calendar.displayId, isNot(itinerary.displayId));
  });
}
