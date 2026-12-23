import 'package:flutter_test/flutter_test.dart';
import 'package:memora/application/dtos/calendar/calendar_itinerary_item_dto.dart';
import 'package:memora/application/models/calendar_event_period.dart';
import 'package:memora/application/queries/calendar/calendar_itinerary_query_service.dart';
import 'package:memora/application/usecases/calendar/get_calendar_itinerary_events_usecase.dart';
import 'package:memora/application/dtos/trip/trip_entry_dto.dart';
import 'package:memora/application/dtos/calendar/calendar_event_dto.dart';

import '../../../../helpers/test_exception.dart';

import 'package:memora/application/exceptions/calendar_trip_load_exception.dart';

void main() {
  test('期間取得した旅程をカレンダー表示予定として返す', () async {
    final period = CalendarEventPeriod(
      from: DateTime(2026, 12, 1),
      to: DateTime(2027, 1, 1),
    );
    final query = _Query([
      CalendarItineraryItemDto(
        id: 'item',
        groupId: 'group',
        tripId: 'trip',
        name: '朝食',
        startDateTime: DateTime(2026, 12, 2, 8),
        endDateTime: DateTime(2026, 12, 2, 9),
      ),
    ]);

    final result = await GetCalendarItineraryEventsUsecase(query)
        .execute('group', period: period);

    expect(query.request, ('group', period));
    expect(result.single.title, '朝食');
    expect(result.single.tripId, 'trip');
    expect(result.single.itineraryItemId, 'item');
  });

  test('旅行と旅程を同じ表示期間で取得し、旅行を終了日まで終日表示する', () async {
    final period = CalendarEventPeriod.forCalendarMonth(DateTime(2026, 12));
    final query = _Query(
      [
        CalendarItineraryItemDto(
          id: 'item',
          groupId: 'group',
          tripId: 'trip',
          name: '朝食',
          startDateTime: DateTime(2026, 12, 2, 8),
          endDateTime: DateTime(2026, 12, 2, 9),
        ),
      ],
      trips: [
        TripEntryDto(
          id: 'trip',
          groupId: 'group',
          year: 2020,
          name: '旅行',
          startDate: DateTime(2026, 12, 1),
          endDate: DateTime(2026, 12, 3),
        ),
      ],
    );

    final result = await GetCalendarItineraryEventsUsecase(query)
        .execute('group', period: period);

    expect(query.tripRequest, ('group', period));
    expect(
      result.map((event) => event.source),
      containsAll([CalendarEventSource.trip, CalendarEventSource.itinerary]),
    );
    final trip = result.singleWhere(
      (event) => event.source == CalendarEventSource.trip,
    );
    expect(trip.title, '旅行');
    expect(trip.tripId, 'trip');
    expect(trip.labelType, 'group');
    expect(trip.isAllDay, isTrue);
    expect(trip.endDateTime, DateTime.utc(2026, 12, 4));
  });

  test('旅行の取得だけに失敗しても取得済みの旅程は表示する', () async {
    final query = _Query([
      CalendarItineraryItemDto(
        id: 'item',
        groupId: 'group',
        tripId: 'trip',
        name: '朝食',
        startDateTime: DateTime(2026, 12, 2, 8),
        endDateTime: DateTime(2026, 12, 2, 9),
      ),
    ], tripFails: true);
    await expectLater(
      GetCalendarItineraryEventsUsecase(query).execute(
        'group',
        period: CalendarEventPeriod.forCalendarMonth(DateTime(2026, 12)),
      ),
      throwsA(
        isA<CalendarTripLoadException>().having(
          (error) => error.itineraryEvents.single.source,
          '旅程の表示種別',
          CalendarEventSource.itinerary,
        ),
      ),
    );
  });
  test('旅程の取得に失敗しても旅行を取得する', () async {
    final period = CalendarEventPeriod.forCalendarMonth(DateTime(2026, 12));
    final query = _Query([], itineraryFails: true);
    await expectLater(
      GetCalendarItineraryEventsUsecase(query).execute('group', period: period),
      throwsA(isA<Exception>()),
    );
    expect(query.tripRequest, ('group', period));
  });
}

class _Query implements CalendarItineraryQueryService {
  _Query(
    this.result, {
    this.trips = const [],
    this.tripFails = false,
    this.itineraryFails = false,
  });

  final List<CalendarItineraryItemDto> result;
  final List<TripEntryDto> trips;
  final bool tripFails;
  final bool itineraryFails;
  (String, CalendarEventPeriod)? request;
  (String, CalendarEventPeriod)? tripRequest;

  @override
  Future<List<TripEntryDto>> getCalendarTrips(
    String groupId, {
    required CalendarEventPeriod period,
  }) async {
    tripRequest = (groupId, period);
    if (tripFails) throw TestException('旅行の取得に失敗');
    return trips;
  }

  @override
  Future<List<CalendarItineraryItemDto>> getCalendarItineraryItems(
    String groupId, {
    required CalendarEventPeriod period,
  }) async {
    request = (groupId, period);
    if (itineraryFails) throw TestException('旅程の取得に失敗');
    return result;
  }
}
