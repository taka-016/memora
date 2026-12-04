import 'package:memora/application/dtos/calendar/calendar_event_dto.dart';
import 'package:memora/application/models/calendar_event_period.dart';
import 'package:memora/application/usecases/calendar/watch_calendar_itinerary_events_usecase.dart';

class FakeWatchCalendarItineraryEventsUsecase
    implements WatchCalendarItineraryEventsUsecase {
  FakeWatchCalendarItineraryEventsUsecase(this._watch);

  final Stream<List<CalendarEventDto>> Function(String, CalendarEventPeriod)
  _watch;

  @override
  Stream<List<CalendarEventDto>> execute(
    String groupId, {
    required CalendarEventPeriod period,
  }) => _watch(groupId, period);
}
