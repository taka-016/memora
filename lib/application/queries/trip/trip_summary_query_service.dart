import 'package:memora/application/dtos/trip/trip_entry_dto.dart';

abstract class TripSummaryQueryService {
  Future<List<TripEntryDto>> getTripSummaries(
    String groupId,
    Set<String> tripIds,
  );
}
