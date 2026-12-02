import 'package:memora/application/dtos/calendar/calendar_itinerary_item_dto.dart';
import 'package:memora/application/models/calendar_event_period.dart';
import 'package:memora/application/dtos/trip/trip_entry_dto.dart';

abstract class CalendarItineraryQueryService {
  Future<List<TripEntryDto>> getCalendarTrips(
    String groupId, {
    required CalendarEventPeriod period,
  });
  Future<List<CalendarItineraryItemDto>> getCalendarItineraryItems(
    String groupId, {
    required CalendarEventPeriod period,
  });
}
