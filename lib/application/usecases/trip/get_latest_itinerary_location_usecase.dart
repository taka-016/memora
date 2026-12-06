import 'package:memora/application/dtos/trip/location_dto.dart';
import 'package:memora/application/queries/trip/location_query_service.dart';

class GetLatestItineraryLocationUsecase {
  const GetLatestItineraryLocationUsecase(this._queryService);

  final LocationQueryService _queryService;

  Future<LocationDto?> execute(String groupId) =>
      _queryService.getLatestItineraryLocation(groupId);
}
