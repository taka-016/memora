import 'package:memora/application/dtos/trip/location_dto.dart';
import 'package:memora/application/queries/trip/location_query_service.dart';

class GetLatestTripLocationUsecase {
  const GetLatestTripLocationUsecase(this._queryService);

  final LocationQueryService _queryService;

  Future<LocationDto?> execute(String groupId) =>
      _queryService.getLatestTripLocation(groupId);
}
