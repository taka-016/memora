import 'package:equatable/equatable.dart';

class LocationBounds extends Equatable {
  const LocationBounds({
    required this.south,
    required this.north,
    required this.west,
    required this.east,
  });

  final double south;
  final double north;
  final double west;
  final double east;

  Iterable<LocationBounds> splitAtDateLine() sync* {
    if (west <= east) {
      yield this;
    } else {
      yield LocationBounds(south: south, north: north, west: west, east: 180);
      yield LocationBounds(south: south, north: north, west: -180, east: east);
    }
  }

  @override
  List<Object> get props => [south, north, west, east];
}
