import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memora/application/services/location_search_service.dart';
import 'package:memora/infrastructure/services/places_sdk_location_search_service.dart';

final locationSearchServiceProvider = Provider<LocationSearchService>((ref) {
  return LocationSearchServiceFactory.create();
});

class LocationSearchServiceFactory {
  static LocationSearchService create() => PlacesSdkLocationSearchService();
}
