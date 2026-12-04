import 'dart:async';

import 'package:memora/application/dtos/calendar/calendar_event_dto.dart';
import 'package:memora/application/dtos/calendar/calendar_itinerary_item_dto.dart';
import 'package:memora/application/dtos/trip/trip_entry_dto.dart';
import 'package:memora/application/mappers/calendar/itinerary_calendar_event_mapper.dart';
import 'package:memora/application/mappers/calendar/trip_calendar_event_mapper.dart';
import 'package:memora/application/models/calendar_event_period.dart';
import 'package:memora/application/queries/calendar/calendar_itinerary_watch_query_service.dart';
import 'package:memora/application/services/calendar/calendar_event_cache.dart';

class WatchCalendarItineraryEventsUsecase {
  const WatchCalendarItineraryEventsUsecase(
    this._queryService, {
    this._cache,
    this._currentOwnerId,
  });

  final CalendarItineraryWatchQueryService _queryService;
  final CalendarEventCache? _cache;
  final String? Function()? _currentOwnerId;

  Stream<List<CalendarEventDto>> execute(
    String groupId, {
    required CalendarEventPeriod period,
  }) {
    final owner = _currentOwnerId?.call();
    var waitingForServer = false;
    var cancelled = false;
    List<CalendarEventDto>? itineraryEvents;
    List<CalendarEventDto>? tripEvents;
    var itemsConfirmed = false;
    var tripsConfirmed = false;
    Object? tripFailure;
    StackTrace? tripFailureStack;
    StreamSubscription<CalendarItinerarySnapshot<CalendarItineraryItemDto>>?
    itemsSubscription;
    StreamSubscription<CalendarItinerarySnapshot<TripEntryDto>>?
    tripsSubscription;
    Future<void> cacheWrites = Future.value();
    late final StreamController<List<CalendarEventDto>> controller;

    void publish() {
      if (cancelled ||
          itineraryEvents == null ||
          tripEvents == null ||
          (waitingForServer &&
              (!itemsConfirmed || (!tripsConfirmed && tripFailure == null)))) {
        return;
      }
      final events = [...tripEvents!, ...itineraryEvents!];
      waitingForServer = false;
      controller.add(events);
      if (tripFailure != null) {
        controller.addError(tripFailure!, tripFailureStack);
      }
      if (owner != null && _cache != null && itemsConfirmed && tripsConfirmed) {
        final previousWrite = cacheWrites;
        Future<void> saveEvents() async {
          await previousWrite;
          try {
            await _cache.saveEvents(owner, groupId, period, events);
          } catch (_) {}
        }

        cacheWrites = saveEvents();
      }
    }

    controller = StreamController<List<CalendarEventDto>>(
      onListen: () async {
        try {
          if (owner != null && _cache != null) {
            final cached = await _cache.loadEvents(owner, groupId, period);
            if (cancelled || owner != _currentOwnerId?.call()) return;
            if (cached != null) {
              waitingForServer = true;
              controller.add(cached);
            }
          }
          itemsSubscription = _queryService
              .watchCalendarItineraryItems(groupId, period: period)
              .listen((snapshot) {
                if (cancelled || owner != _currentOwnerId?.call()) return;
                itemsConfirmed = snapshot.isConfirmed;
                itineraryEvents = ItineraryCalendarEventMapper.toCalendarEvents(
                  snapshot.data,
                );
                publish();
              }, onError: controller.addError);
          tripsSubscription = _queryService
              .watchCalendarTrips(groupId, period: period)
              .listen(
                (snapshot) {
                  if (cancelled || owner != _currentOwnerId?.call()) return;
                  tripFailure = null;
                  tripFailureStack = null;
                  tripsConfirmed = snapshot.isConfirmed;
                  tripEvents = TripCalendarEventMapper.toCalendarEvents(
                    snapshot.data,
                  );
                  publish();
                },
                onError: (Object error, StackTrace stack) {
                  if (cancelled || owner != _currentOwnerId?.call()) return;
                  tripFailure = error;
                  tripFailureStack = stack;
                  tripsConfirmed = false;
                  tripEvents = const [];
                  publish();
                },
              );
        } catch (error, stack) {
          if (!cancelled) controller.addError(error, stack);
        }
      },
      onCancel: () async {
        cancelled = true;
        await Future.wait([
          if (itemsSubscription != null) itemsSubscription!.cancel(),
          if (tripsSubscription != null) tripsSubscription!.cancel(),
        ]);
      },
    );
    return controller.stream;
  }
}
