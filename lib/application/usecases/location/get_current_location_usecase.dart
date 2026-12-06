import 'package:memora/core/models/coordinate.dart';
import 'package:memora/application/services/current_location_service.dart';

class GetCurrentLocationUsecase {
  GetCurrentLocationUsecase(this._currentLocationService);

  final CurrentLocationService _currentLocationService;

  Future<Coordinate?> executeIfPermitted() {
    return _currentLocationService.getCurrentLocation(requestPermission: false);
  }

  Future<Coordinate?> execute() {
    return _currentLocationService.getCurrentLocation();
  }
}
