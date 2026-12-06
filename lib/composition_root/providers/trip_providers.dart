import 'package:memora/application/models/app_capabilities.dart';
import 'package:memora/application/usecases/trip/save_calendar_itinerary_item_usecase.dart';

import 'package:memora/composition_root/providers/app_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memora/application/usecases/trip/create_trip_entry_usecase.dart';
import 'package:memora/application/usecases/trip/delete_trip_entry_usecase.dart';
import 'package:memora/application/usecases/trip/get_itinerary_items_by_trip_id_usecase.dart';
import 'package:memora/application/usecases/trip/get_latest_trip_location_usecase.dart';
import 'package:memora/application/usecases/trip/get_locations_in_area_usecase.dart';
import 'package:memora/application/usecases/trip/get_map_trip_summaries_usecase.dart';
import 'package:memora/presentation/notifiers/member/current_member_notifier.dart';
import 'package:memora/application/usecases/trip/get_tasks_by_trip_id_usecase.dart';
import 'package:memora/application/usecases/trip/get_trip_entries_usecase.dart';
import 'package:memora/application/usecases/trip/get_trip_entry_by_id_usecase.dart';
import 'package:memora/application/usecases/trip/update_trip_entry_usecase.dart';
import 'package:memora/composition_root/factories/query_service_factory.dart';
import 'package:memora/composition_root/factories/repository_factory.dart';

final saveCalendarItineraryItemUsecaseProvider =
    Provider<SaveCalendarItineraryItemUsecase>(
      (ref) => SaveCalendarItineraryItemUsecase(
        ref.watch(updateTripEntryUsecaseProvider),
      ),
    );

final createTripEntryUsecaseProvider = Provider<CreateTripEntryUsecase>((ref) {
  return CreateTripEntryUsecase(ref.watch(tripEntryRepositoryProvider));
});

final deleteTripEntryUsecaseProvider = Provider<DeleteTripEntryUsecase>((ref) {
  return DeleteTripEntryUsecase(ref.watch(tripEntryRepositoryProvider));
});

final getItineraryItemsByTripIdUsecaseProvider =
    Provider<GetItineraryItemsByTripIdUsecase>((ref) {
      return GetItineraryItemsByTripIdUsecase(
        ref.watch(itineraryItemQueryServiceProvider),
      );
    });

final getLatestTripLocationUsecaseProvider =
    Provider<GetLatestTripLocationUsecase>((ref) {
      ref.watch(appCapabilitiesProvider).requireAvailable(AppFeature.maps);
      return GetLatestTripLocationUsecase(
        ref.watch(locationQueryServiceProvider),
      );
    });

final getLocationsInAreaUsecaseProvider = Provider<GetLocationsInAreaUsecase>((
  ref,
) {
  ref.watch(appCapabilitiesProvider).requireAvailable(AppFeature.maps);
  return GetLocationsInAreaUsecase(ref.watch(locationQueryServiceProvider));
});

final getTasksByTripIdUsecaseProvider = Provider<GetTasksByTripIdUsecase>((
  ref,
) {
  return GetTasksByTripIdUsecase(ref.watch(taskQueryServiceProvider));
});

final getTripEntriesUsecaseProvider = Provider<GetTripEntriesUsecase>((ref) {
  return GetTripEntriesUsecase(ref.watch(tripEntryQueryServiceProvider));
});

final getMapTripSummariesUsecaseProvider =
    Provider.autoDispose<GetMapTripSummariesUsecase>((ref) {
      ref.watch(appCapabilitiesProvider).requireAvailable(AppFeature.maps);
      ref.watch(
        currentMemberNotifierProvider.select(
          (state) => (state.member?.id, state.member?.accountId),
        ),
      );
      return GetMapTripSummariesUsecase(
        ref.watch(mapTripSummaryQueryServiceProvider),
        ref.watch(appClockProvider),
      );
    });

final getTripEntryByIdUsecaseProvider = Provider<GetTripEntryByIdUsecase>((
  ref,
) {
  return GetTripEntryByIdUsecase(ref.watch(tripEntryQueryServiceProvider));
});

final updateTripEntryUsecaseProvider = Provider<UpdateTripEntryUsecase>((ref) {
  return UpdateTripEntryUsecase(ref.watch(tripEntryRepositoryProvider));
});
