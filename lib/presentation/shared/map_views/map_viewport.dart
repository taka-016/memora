import 'package:flutter/widgets.dart';
import 'package:memora/application/dtos/trip/location_bounds.dart';
import 'package:memora/core/models/coordinate.dart';

class MapCamera {
  const MapCamera({
    required this.target,
    this.zoom = 15,
    this.bearing = 0,
    this.tilt = 0,
  });

  final Coordinate target;
  final double zoom;
  final double bearing;
  final double tilt;
}

class MapViewport {
  const MapViewport({
    required this.initialCamera,
    required this.boundsRetry,
    required this.onCameraMoveStarted,
    required this.onVisibleRegionChanged,
    required this.onVisibleRegionError,
    this.onPinHidden,
    this.emptyOverlay,
  });

  final MapCamera? initialCamera;
  final int boundsRetry;
  final void Function() onCameraMoveStarted;
  final void Function(MapCamera, LocationBounds) onVisibleRegionChanged;
  final void Function() onVisibleRegionError;
  final VoidCallback? onPinHidden;
  final Widget? emptyOverlay;
}
