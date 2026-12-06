import 'package:memora/application/queries/trip/location_query_service.dart';
import 'package:memora/core/models/geographic_bounds.dart';

class GetLocationsInAreaUsecase {
  GetLocationsInAreaUsecase(this._locations);

  final LocationQueryService _locations;

  Future<MapVisitLocationsResult> execute(
    String groupId,
    GeographicBounds area,
  ) => _locations.getLocationsInArea(groupId, area);
}
