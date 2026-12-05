import 'package:memora/application/dtos/trip/location_bounds.dart';
import 'package:memora/application/dtos/trip/location_dto.dart';

abstract class LocationQueryService {
  Future<List<LocationDto>> getLocationsInBounds(
    String groupId,
    LocationBounds bounds,
  );
}
