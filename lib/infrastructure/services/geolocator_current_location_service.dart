import 'package:geolocator/geolocator.dart';
import 'package:memora/application/services/current_location_service.dart';
import 'package:memora/core/models/coordinate.dart';

class GeolocatorCurrentLocationService implements CurrentLocationService {
  @override
  Future<Coordinate?> getCurrentLocation({
    bool requestPermission = true,
  }) async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (requestPermission) await Geolocator.openLocationSettings();
      return null;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied && requestPermission) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return null;
      }
    }
    if (permission == LocationPermission.deniedForever ||
        (!requestPermission &&
            permission != LocationPermission.whileInUse &&
            permission != LocationPermission.always)) {
      return null;
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: requestPermission
          ? null
          : const LocationSettings(timeLimit: Duration(seconds: 3)),
    );
    return Coordinate(
      latitude: position.latitude,
      longitude: position.longitude,
    );
  }
}
