import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:memora/application/dtos/calendar/calendar_event_dto.dart';
import 'package:memora/application/models/calendar_event_period.dart';
import 'package:memora/infrastructure/services/shared_calendar_cache.dart';

void main() {
  test('旅行と旅程のIDが同じでも両方を保持し旅行削除で両方を除く', () async {
    final directory = await Directory.systemTemp.createTemp('trip-same-id-');
    addTearDown(() => directory.delete(recursive: true));
    final cache = SharedCalendarCache(
      directory: () async => directory,
      namespace: 'calendar_itineraries_v1',
    );
    final period = CalendarEventPeriod.forCalendarMonth(DateTime(2026, 12));
    final trip = CalendarEventDto(
      id: 'same',
      groupId: 'g',
      title: '旅行',
      startDateTime: DateTime.utc(2026, 12, 1),
      endDateTime: DateTime.utc(2026, 12, 4),
      isAllDay: true,
      source: CalendarEventSource.trip,
      tripId: 'same',
    );
    final item = CalendarEventDto(
      id: 'same',
      groupId: 'g',
      title: '旅程',
      startDateTime: DateTime(2026, 12, 2, 8),
      endDateTime: DateTime(2026, 12, 2, 9),
      isAllDay: false,
      source: CalendarEventSource.itinerary,
      tripId: 'same',
      itineraryItemId: 'same',
    );
    await cache.saveEvents('owner', 'g', period, [trip, item]);
    expect(
      (await cache.loadEvents('owner', 'g', period))!.map((e) => e.source),
      containsAll([CalendarEventSource.trip, CalendarEventSource.itinerary]),
    );
    await cache.applyTripChange(
      'owner',
      'same',
      [],
      committedAt: DateTime.now().microsecondsSinceEpoch + 1,
    );
    expect(await cache.loadEvents('owner', 'g', period), isEmpty);
  });

  test('初回取得中の旅行削除でも削除前の取得結果を採用しない', () async {
    final directory = await Directory.systemTemp.createTemp(
      'itinerary-delete-',
    );
    addTearDown(() => directory.delete(recursive: true));
    final cache = SharedCalendarCache(
      directory: () async => directory,
      namespace: 'calendar_itineraries_v1',
    );
    final period = CalendarEventPeriod.forCalendarMonth(DateTime(2026, 12));
    final event = CalendarEventDto(
      id: 'item',
      groupId: 'g',
      title: '削除前',
      startDateTime: DateTime(2026, 12, 2, 8),
      endDateTime: DateTime(2026, 12, 2, 9),
      isAllDay: false,
      source: CalendarEventSource.itinerary,
      tripId: 'trip',
      itineraryItemId: 'item',
    );
    await cache.applyTripChange(
      'owner',
      'trip',
      [],
      groupId: 'g',
      committedAt: 20,
    );
    expect(
      await cache.saveEvents('owner', 'g', period, [event], observedAt: 10),
      isFalse,
    );
    expect(await cache.loadEvents('owner', 'g', period), isNull);
    expect(
      await cache.saveEvents('owner', 'g', period, [], observedAt: 30),
      isTrue,
    );
    expect(await cache.loadEvents('owner', 'g', period), isEmpty);
  });

  test('旅行の変更で旧月から旅程を除き新月へ反映し削除後も残さない', () async {
    final directory = await Directory.systemTemp.createTemp(
      'itinerary-change-',
    );
    addTearDown(() => directory.delete(recursive: true));
    final cache = SharedCalendarCache(
      directory: () async => directory,
      namespace: 'calendar_itineraries_v1',
    );
    final december = CalendarEventPeriod.forCalendarMonth(DateTime(2026, 12));
    final january = CalendarEventPeriod.forCalendarMonth(DateTime(2027, 1));
    final original = CalendarEventDto(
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
    await cache.saveEvents('owner', 'g', december, [original], observedAt: 10);
    await cache.saveEvents('owner', 'g', january, [], observedAt: 10);
    final moved = original.copyWith(
      startDateTime: DateTime(2027, 1, 2, 8),
      endDateTime: DateTime(2027, 1, 2, 9),
    );
    await cache.applyTripChange('owner', 'trip', [moved], committedAt: 20);
    expect(await cache.loadEvents('owner', 'g', december), isEmpty);
    expect(await cache.loadEvents('owner', 'g', january), [moved]);
    await cache.saveEvents('owner', 'g', december, [original], observedAt: 15);
    expect(await cache.loadEvents('owner', 'g', december), isEmpty);
    await cache.applyTripChange('owner', 'trip', [], committedAt: 30);
    expect(await cache.loadEvents('owner', 'g', january), isEmpty);
  });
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
