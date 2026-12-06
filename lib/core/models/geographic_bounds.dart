import 'package:equatable/equatable.dart';
import 'package:memora/core/models/coordinate.dart';

class GeographicBounds extends Equatable {
  const GeographicBounds({
    required this.south,
    required this.north,
    required this.west,
    required this.east,
  });

  final double south;
  final double north;
  final double west;
  final double east;

  bool contains(Coordinate coordinate) {
    return coordinate.latitude >= south &&
        coordinate.latitude <= north &&
        (west <= east
            ? coordinate.longitude >= west && coordinate.longitude <= east
            : coordinate.longitude >= west || coordinate.longitude <= east);
  }

  @override
  List<Object> get props => [south, north, west, east];
}
