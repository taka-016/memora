import 'package:memora/application/dtos/calendar/calendar_itinerary_item_dto.dart';
import 'package:memora/application/models/calendar_event_period.dart';

abstract class CalendarItineraryQueryService {
  Future<List<CalendarItineraryItemDto>> getCalendarItineraryItems(
    String groupId, {
    required CalendarEventPeriod period,
  });
}
