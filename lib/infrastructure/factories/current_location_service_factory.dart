import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memora/application/services/current_location_service.dart';
import 'package:memora/infrastructure/services/geolocator_current_location_service.dart';

final currentLocationServiceProvider = Provider<CurrentLocationService>((ref) {
  return CurrentLocationServiceFactory.create();
});

class CurrentLocationServiceFactory {
  static CurrentLocationService create() => GeolocatorCurrentLocationService();
}
