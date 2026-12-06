import 'package:flutter/foundation.dart';
import 'package:memora/core/models/coordinate.dart';
import 'package:memora/core/models/geographic_bounds.dart';

typedef MapCameraPosition = ({
  Coordinate target,
  double zoom,
  double bearing,
  double tilt,
});

class MapViewport {
  const MapViewport({
    required this.initialPosition,
    required this.onChanged,
    required this.onMoveStarted,
    required this.onReadFailed,
    required this.onLocationClosed,
  });

  final MapCameraPosition? initialPosition;
  final void Function(GeographicBounds, MapCameraPosition) onChanged;
  final VoidCallback onMoveStarted;
  final VoidCallback onReadFailed;
  final VoidCallback onLocationClosed;
}
