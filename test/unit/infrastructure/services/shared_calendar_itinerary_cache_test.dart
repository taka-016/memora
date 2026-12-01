import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:memora/application/dtos/calendar/calendar_event_dto.dart';
import 'package:memora/application/models/calendar_event_period.dart';
import 'package:memora/infrastructure/services/shared_calendar_cache.dart';

void main() {
  test('旅程の共有キャッシュで種別と旅行IDを保持し通常予定と所有者を分離する', () async {
    final directory = await Directory.systemTemp.createTemp('itinerary-cache-');
    addTearDown(() => directory.delete(recursive: true));
    final cache = SharedCalendarCache(
      directory: () async => directory,
      namespace: 'calendar_itineraries_v1',
    );
    final calendar = SharedCalendarCache(directory: () async => directory);
    final period = CalendarEventPeriod.forCalendarMonth(DateTime(2026, 12));
    final event = CalendarEventDto(
      id: 'item',
      groupId: 'g',
      title: '旅程',
      startDateTime: DateTime(2026, 12, 2, 8),
      endDateTime: DateTime(2026, 12, 2, 9),
      isAllDay: false,
      source: CalendarEventSource.itinerary,
      tripId: 'trip',
      itineraryItemId: 'item',
    );
    await cache.saveEvents('owner', 'g', period, [event]);
    expect((await cache.loadEvents('owner', 'g', period))!.single, event);
    expect(await calendar.loadEvents('owner', 'g', period), isNull);
    expect(await cache.loadEvents('another', 'g', period), isNull);
  });
}
