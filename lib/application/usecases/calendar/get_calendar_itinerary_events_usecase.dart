import 'dart:async';

import 'package:memora/application/exceptions/calendar_itinerary_load_exception.dart';
import 'package:memora/application/dtos/calendar/calendar_event_dto.dart';
import 'package:memora/application/mappers/calendar/itinerary_calendar_event_mapper.dart';
import 'package:memora/application/models/calendar_event_period.dart';
import 'package:memora/application/queries/calendar/calendar_itinerary_query_service.dart';
import 'package:memora/application/mappers/calendar/trip_calendar_event_mapper.dart';
import 'package:memora/application/exceptions/calendar_trip_load_exception.dart';

class GetCalendarItineraryEventsUsecase {
  const GetCalendarItineraryEventsUsecase(this._queryService);

  final CalendarItineraryQueryService _queryService;

  Future<List<CalendarEventDto>> executeTrips(
    String groupId, {
    required CalendarEventPeriod period,
  }) async => TripCalendarEventMapper.toCalendarEvents(
    await _queryService.getCalendarTrips(groupId, period: period),
  );

  Future<List<CalendarEventDto>> executeItinerary(
    String groupId, {
    required CalendarEventPeriod period,
  }) async => ItineraryCalendarEventMapper.toCalendarEvents(
    await _queryService.getCalendarItineraryItems(groupId, period: period),
  );

  Future<List<CalendarEventDto>> execute(
    String groupId, {
    required CalendarEventPeriod period,
  }) async {
    try {
      final (itinerary, trips) = await (
        executeItinerary(groupId, period: period),
        executeTrips(groupId, period: period),
      ).wait;
      return [...itinerary, ...trips];
    } on ParallelWaitError<
      (List<CalendarEventDto>?, List<CalendarEventDto>?),
      (AsyncError?, AsyncError?)
    > catch (error) {
      final (itinerary, trips) = error.values;
      if (itinerary != null) throw CalendarTripLoadException(itinerary);
      if (trips != null) throw CalendarItineraryLoadException(trips);
      final failure = error.errors.$1!;
      Error.throwWithStackTrace(failure.error, failure.stackTrace);
    }
  }
}
