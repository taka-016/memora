import 'package:memora/application/dtos/trip/trip_entry_dto.dart';
import 'package:memora/application/queries/trip/trip_summary_query_service.dart';

class GetTripSummariesUsecase {
  const GetTripSummariesUsecase(this._query);

  final TripSummaryQueryService _query;

  Future<List<TripEntryDto>> execute(String groupId, Set<String> tripIds) =>
      _query.getTripSummaries(groupId, tripIds);
}
