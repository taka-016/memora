import 'package:equatable/equatable.dart';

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

  @override
  List<Object> get props => [south, north, west, east];
}
