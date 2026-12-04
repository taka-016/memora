import 'package:memora/application/dtos/calendar/calendar_itinerary_item_dto.dart';
import 'package:memora/application/dtos/trip/trip_entry_dto.dart';
import 'package:memora/application/models/calendar_event_period.dart';

typedef CalendarItinerarySnapshot<T> = ({List<T> data, bool isConfirmed});

abstract interface class CalendarItineraryWatchQueryService {
  Stream<CalendarItinerarySnapshot<TripEntryDto>> watchCalendarTrips(
    String groupId, {
    required CalendarEventPeriod period,
  });

  Stream<CalendarItinerarySnapshot<CalendarItineraryItemDto>>
  watchCalendarItineraryItems(
    String groupId, {
    required CalendarEventPeriod period,
  });
}
