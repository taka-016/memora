import 'package:memora/application/dtos/trip/itinerary_item_dto.dart';
import 'package:memora/application/dtos/trip/location_dto.dart';
import 'package:memora/application/dtos/trip/trip_entry_dto.dart';
import 'package:memora/application/exceptions/application_validation_exception.dart';
import 'package:memora/application/usecases/trip/update_trip_entry_usecase.dart';

class SaveCalendarItineraryItemUsecase {
  const SaveCalendarItineraryItemUsecase(this._update);
  final UpdateTripEntryUsecase _update;

  Future<TripEntryDto> execute(
    TripEntryDto trip,
    ItineraryItemDto item, {
    required bool isNew,
    required List<LocationDto> locations,
  }) async {
    final items = trip.itineraryItems ?? const <ItineraryItemDto>[];
    final existing = items.where((value) => value.id == item.id).firstOrNull;
    if (item.tripId != trip.id ||
        (isNew ? existing != null : existing == null)) {
      throw const ApplicationValidationException('旅行または旅程が変更されています。開き直してください');
    }
    final updated = trip.copyWith(
      itineraryItems: [
        for (final current in items) current.id == item.id ? item : current,
        if (isNew) item,
      ],
      locations: locations,
    );
    await _update.execute(updated);
    return updated;
  }
}
