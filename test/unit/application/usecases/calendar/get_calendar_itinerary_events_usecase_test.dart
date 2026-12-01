import 'package:flutter_test/flutter_test.dart';
import 'package:memora/application/dtos/calendar/calendar_itinerary_item_dto.dart';
import 'package:memora/application/models/calendar_event_period.dart';
import 'package:memora/application/queries/calendar/calendar_itinerary_query_service.dart';
import 'package:memora/application/usecases/calendar/get_calendar_itinerary_events_usecase.dart';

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
}

class _Query implements CalendarItineraryQueryService {
  _Query(this.result);

  final List<CalendarItineraryItemDto> result;
  (String, CalendarEventPeriod)? request;

  @override
  Future<List<CalendarItineraryItemDto>> getCalendarItineraryItems(
    String groupId, {
    required CalendarEventPeriod period,
  }) async {
    request = (groupId, period);
    return result;
  }
}
