import 'package:flutter_test/flutter_test.dart';
import 'package:memora/application/dtos/trip/location_dto.dart';
import 'package:memora/application/queries/trip/location_query_service.dart';
import 'package:memora/application/usecases/trip/get_locations_in_area_usecase.dart';
import 'package:memora/core/models/geographic_bounds.dart';

void main() {
  test('指定されたグループと区画を訪問場所の取得条件に渡す', () async {
    final query = _RecordingLocationQueryService();
    const bounds = GeographicBounds(south: 35, north: 36, west: 139, east: 140);

    await GetLocationsInAreaUsecase(query).execute('group-1', bounds);

    expect(query.request, ('group-1', bounds));
  });
}

class _RecordingLocationQueryService implements LocationQueryService {
  (String, GeographicBounds)? request;

  @override
  Future<LocationDto?> getLatestItineraryLocation(String groupId) async => null;

  @override
  Future<MapVisitLocationsResult> getLocationsInArea(
    String groupId,
    GeographicBounds area,
  ) async {
    request = (groupId, area);
    return (locations: const <LocationDto>[], isComplete: true);
  }
}
