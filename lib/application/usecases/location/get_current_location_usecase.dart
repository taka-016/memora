import 'package:memora/core/models/coordinate.dart';
import 'package:memora/application/services/current_location_service.dart';

class GetCurrentLocationUsecase {
  GetCurrentLocationUsecase(this._currentLocationService);

  final CurrentLocationService _currentLocationService;

  Future<Coordinate?> execute({bool interactive = true}) {
    return _currentLocationService.getCurrentLocation(interactive: interactive);
  }
}
