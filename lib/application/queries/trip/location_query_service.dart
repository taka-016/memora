import 'package:memora/application/dtos/trip/location_dto.dart';
import 'package:memora/core/models/geographic_bounds.dart';

typedef MapVisitLocationsResult = ({
  List<LocationDto> locations,
  bool isComplete,
});

abstract class LocationQueryService {
  Future<LocationDto?> getLatestItineraryLocation(String groupId);

  // 区画の北端・東端は隣の区画に含める。緯度90度・経度180度は取得対象に含める。
  Future<MapVisitLocationsResult> getLocationsInArea(
    String groupId,
    GeographicBounds area,
  );
}
