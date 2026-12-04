import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memora/application/dtos/calendar/calendar_event_dto.dart';
import 'package:memora/composition_root/providers/app_providers.dart';
import 'package:memora/composition_root/providers/calendar_itinerary_providers.dart';
import 'package:memora/infrastructure/time/fixed_app_clock.dart';
import 'package:memora/presentation/notifiers/calendar/calendar_itinerary_notifier.dart';

import '../../../../helpers/fake_watch_calendar_itinerary_events_usecase.dart';
import '../../../../helpers/test_exception.dart';

void main() {
  test('月別に旅程を購読し失敗後も取得済み旅程を保ち再試行できる', () async {
    final streams =
        <DateTime, List<StreamController<List<CalendarEventDto>>>>{};
    final container = ProviderContainer(
      overrides: [
        appClockProvider.overrideWithValue(
          FixedAppClock(DateTime(2026, 12, 2)),
        ),
        watchCalendarItineraryEventsUsecaseProvider.overrideWithValue(
          FakeWatchCalendarItineraryEventsUsecase((group, period) {
            final stream = StreamController<List<CalendarEventDto>>();
            (streams[period.from] ??= []).add(stream);
            return stream.stream;
          }),
        ),
      ],
    );
    addTearDown(() async {
      container.dispose();
      for (final stream in streams.values.expand((v) => v)) {
        await stream.close();
      }
    });
    final provider = calendarItineraryNotifierProvider('g');
    container.listen(provider, (_, _) {});
    final notifier = container.read(provider.notifier);
    notifier.selectDate(DateTime(2026, 12, 2));
    final event = CalendarEventDto(
      id: 'item',
      groupId: 'g',
      title: '朝食',
      startDateTime: DateTime(2026, 12, 2, 8),
      endDateTime: DateTime(2026, 12, 2, 9),
      isAllDay: false,
      source: CalendarEventSource.itinerary,
      tripId: 'trip',
      itineraryItemId: 'item',
    );
    streams[DateTime(2026, 12)]!.last.add([event]);
    await Future<void>(() {});
    expect(container.read(provider).events, [event]);
    streams[DateTime(2026, 12)]!.last.addError(TestException('取得失敗'));
    await Future<void>(() {});
    expect(container.read(provider).events, [event]);
    expect(container.read(provider).loadError, contains('旅程'));
    notifier.selectDate(DateTime(2027, 1));
    notifier.selectDate(DateTime(2026, 12, 2));
    expect(streams[DateTime(2026, 12)], hasLength(1));
    await notifier.load();
    expect(streams[DateTime(2026, 12)], hasLength(2));
    streams[DateTime(2026, 12)]!.last.add([]);
    await Future<void>(() {});
    expect(container.read(provider).events, isEmpty);
    expect(container.read(provider).loadError, isEmpty);
  });
}
