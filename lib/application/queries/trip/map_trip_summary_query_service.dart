import 'package:memora/application/dtos/trip/trip_entry_dto.dart';

abstract interface class MapTripSummaryQueryService {
  Future<({TripEntryDto? trip, bool isComplete})> getTripSummary(
    String groupId,
    String tripId,
  );
}
