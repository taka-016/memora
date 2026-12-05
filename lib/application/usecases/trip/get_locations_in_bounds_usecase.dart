import 'package:memora/application/dtos/trip/location_bounds.dart';
import 'package:memora/application/dtos/trip/location_dto.dart';
import 'package:memora/application/queries/trip/location_query_service.dart';

class GetLocationsInBoundsUsecase {
  const GetLocationsInBoundsUsecase(this._query);

  final LocationQueryService _query;

  Future<List<LocationDto>> execute(String groupId, LocationBounds bounds) =>
      _query.getLocationsInBounds(groupId, bounds);
}
