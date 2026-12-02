import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memora/application/dtos/calendar/calendar_event_dto.dart';
import 'package:memora/application/models/app_mode.dart';
import 'package:memora/application/models/calendar_event_period.dart';
import 'package:memora/application/queries/calendar/calendar_itinerary_query_service.dart';
import 'package:memora/application/usecases/calendar/get_calendar_itinerary_events_usecase.dart';
import 'package:memora/composition_root/factories/query_service_factory.dart';
import 'package:memora/composition_root/providers/shared_calendar_cache_providers.dart';
import 'package:memora/infrastructure/config/resolved_app_mode_provider.dart';
import 'package:memora/infrastructure/queries/calendar/firestore_calendar_itinerary_query_service.dart';
import 'package:memora/infrastructure/services/shared_calendar_cache.dart';
import 'package:memora/application/dtos/trip/trip_entry_dto.dart';
import 'package:memora/application/dtos/calendar/calendar_itinerary_item_dto.dart';
import 'package:memora/application/mappers/calendar/itinerary_calendar_event_mapper.dart';
import 'package:memora/application/mappers/calendar/trip_calendar_event_mapper.dart';

typedef ApplyCalendarTripChange = Future<void> Function(
  String tripId,
  TripEntryDto? trip, {
  String? groupId,
});
final captureCalendarTripChangeProvider =
    Provider<ApplyCalendarTripChange Function()>((ref) {
      return () {
        final online = ref.read(appModeProvider) == AppMode.online;
        final currentOwner = ref.read(onlineCalendarCacheOwnerProvider);
        final owner = online ? currentOwner() : null;
        return (tripId, trip, {groupId}) async {
          if (owner == null || !ref.mounted || owner != currentOwner()) return;
          await ref
              .read(sharedCalendarItineraryCacheProvider)
              .applyTripChange(
                owner,
                tripId,
                [
                  if (trip?.startDate != null && trip?.endDate != null)
                    TripCalendarEventMapper.toCalendarEvent(trip!),
                  for (final item in trip?.itineraryItems ?? [])
                    if (item.startDateTime != null && item.endDateTime != null)
                      ItineraryCalendarEventMapper.toCalendarEvent(
                        CalendarItineraryItemDto(
                          id: item.id,
                          groupId: trip!.groupId,
                          tripId: tripId,
                          name: item.name,
                          startDateTime: item.startDateTime!,
                          endDateTime: item.endDateTime!,
                          memo: item.memo,
                        ),
                      ),
                ],
                groupId: groupId ?? trip?.groupId,
                committedAt: DateTime.now().microsecondsSinceEpoch,
              );
        };
      };
    });

final sharedCalendarItineraryCacheProvider = Provider<SharedCalendarCache>(
  (ref) => SharedCalendarCache(namespace: 'calendar_itineraries_v2'),
);

final calendarItineraryQueryServiceProvider =
    Provider<CalendarItineraryQueryService>(
      (ref) =>
          QueryServiceFactory.create<CalendarItineraryQueryService>(ref: ref),
    );

final getCalendarItineraryEventsUsecaseProvider =
    Provider<GetCalendarItineraryEventsUsecase>(
      (ref) => GetCalendarItineraryEventsUsecase(
        ref.watch(calendarItineraryQueryServiceProvider),
      ),
    );

typedef WatchCalendarItineraryEvents = Stream<List<CalendarEventDto>> Function(
  String groupId,
  CalendarEventPeriod period,
);

final watchCalendarItineraryEventsProvider =
    Provider<WatchCalendarItineraryEvents?>((ref) {
      if (ref.watch(appModeProvider) == AppMode.offline) return null;
      return FirestoreCalendarItineraryQueryService(
        ref.watch(firebaseFirestoreProvider),
        cache: ref.watch(sharedCalendarItineraryCacheProvider),
        currentOwnerId: ref.watch(onlineCalendarCacheOwnerProvider),
      ).watch;
    });
