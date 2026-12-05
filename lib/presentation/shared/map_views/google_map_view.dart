import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:memora/application/dtos/location/location_candidate_dto.dart';
import 'package:memora/application/dtos/trip/location_bounds.dart';
import 'package:memora/application/dtos/trip/location_dto.dart';
import 'package:memora/core/app_logger.dart';
import 'package:memora/presentation/shared/map_views/map_viewport.dart';
import 'package:memora/core/models/coordinate.dart';
import 'package:memora/presentation/shared/map_views/map_view_builder.dart';

class GoogleMapView extends StatelessWidget {
  final List<LocationDto> locations;
  final ValueChanged<Coordinate>? onMapLongTapped;
  final ValueChanged<LocationCandidateDto>? onSearchedLocationSelected;
  final ValueChanged<LocationDto>? onLocationTapped;
  final LocationDto? selectedLocation;
  final LocationDto? focusedLocation;
  final Widget? topLeadingOverlay;
  final MapViewport? viewport;
  final bool highlightSelectedLocation;
  final LocationDetailBuilder locationDetailBuilder;
  final Coordinate? Function() currentCoordinate;
  final Future<Coordinate?> Function() getCurrentLocation;
  final Widget Function(ValueChanged<LocationCandidateDto>) searchBarBuilder;

  const GoogleMapView({
    super.key,
    required this.locations,
    this.onMapLongTapped,
    this.onSearchedLocationSelected,
    this.onLocationTapped,
    this.selectedLocation,
    this.focusedLocation,
    this.topLeadingOverlay,
    this.viewport,
    this.highlightSelectedLocation = false,
    required this.locationDetailBuilder,
    required this.currentCoordinate,
    required this.getCurrentLocation,
    required this.searchBarBuilder,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => HookBuilder(
      builder: (context) => _buildViewport(context, constraints.biggest),
    ),
  );

  Widget _buildViewport(BuildContext context, Size mapSize) {
    const fallbackPosition = LatLng(35.681236, 139.767125); // 東京駅

    final mapController = useState<GoogleMapController?>(null);
    final cameraPosition = useRef<CameraPosition?>(null);
    final settledCameraPosition = useState<CameraPosition?>(null);
    final visibleRegionRequest = useRef(0);
    final cameraMoving = useState(false);
    final compassBearing = useValueNotifier(
      viewport?.initialCamera?.bearing ?? 0.0,
    );
    final isBottomSheetVisible = useState(false);
    final selectedLocationState = useState<LocationDto?>(null);
    final previousSelectedLocation = useRef<LocationDto?>(null);
    final previousFocusedLocation = useRef<LocationDto?>(null);
    final grayMarkerIcon = useFuture(
      useMemoized(() => createGrayMarkerIcon(), const []),
    );

    void animateToPosition(LatLng position) {
      mapController.value?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: position, zoom: 15),
        ),
      );
    }

    LatLng getCurrentOrFallbackPosition() {
      final selected = selectedLocation;
      if (selected != null) {
        return LatLng(selected.latitude, selected.longitude);
      }
      final focused = focusedLocation;
      if (focused != null) {
        return LatLng(focused.latitude, focused.longitude);
      }
      if (viewport == null && locations.isNotEmpty) {
        final firstLocation = locations.first;
        return LatLng(firstLocation.latitude, firstLocation.longitude);
      }
      final coordinate = currentCoordinate();
      return coordinate != null
          ? LatLng(coordinate.latitude, coordinate.longitude)
          : fallbackPosition;
    }

    final initialPosition = useMemoized(() {
      final saved = viewport?.initialCamera;
      return saved == null
          ? CameraPosition(target: getCurrentOrFallbackPosition(), zoom: 15)
          : CameraPosition(
              target: LatLng(saved.target.latitude, saved.target.longitude),
              zoom: saved.zoom,
              bearing: saved.bearing,
              tilt: saved.tilt,
            );
    });

    final distinctLocations = useMemoized(
      () => _uniqueLocationsByCoordinate(locations),
      [locations],
    );
    final settled = settledCameraPosition.value ?? initialPosition;
    final needsProjection =
        viewport != null && (settled.bearing % 360 != 0 || settled.tilt != 0);
    final controller = mapController.value;
    final projectLocations =
        needsProjection &&
        distinctLocations.isNotEmpty &&
        !cameraMoving.value &&
        controller != null;
    // Android の投影座標は物理ピクセルで返る。
    final screenSize =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.android
        ? mapSize * MediaQuery.devicePixelRatioOf(context)
        : mapSize;
    final projectedLocations = useFuture(
      useMemoized(
        () async {
          if (!projectLocations) return const <LocationDto>[];
          await WidgetsBinding.instance.endOfFrame;
          if (!context.mounted) return const <LocationDto>[];
          return _locationsOnScreen(controller, screenSize, distinctLocations);
        },
        [projectLocations, controller, distinctLocations, settled, screenSize],
      ),
      preserveState: false,
    );
    final visibleLocations = needsProjection && distinctLocations.isNotEmpty
        ? (projectLocations ? projectedLocations.data : null)
        : distinctLocations;
    final navigationLocations = cameraMoving.value
        ? const <LocationDto>[]
        : visibleLocations ?? const <LocationDto>[];
    final emptyOverlay = viewport?.emptyOverlay;
    final selected = selectedLocationState.value;
    final pinOutside =
        viewport != null &&
        !cameraMoving.value &&
        selected != null &&
        visibleLocations != null &&
        !visibleLocations.any((item) => _hasSameCoordinate(item, selected));

    Future<void> reportVisibleRegion(GoogleMapController controller) async {
      final listener = viewport;
      if (listener == null || cameraMoving.value) return;
      final request = ++visibleRegionRequest.value;
      final position = cameraPosition.value ?? initialPosition;
      try {
        final bounds = await controller.getVisibleRegion();
        if (!context.mounted || request != visibleRegionRequest.value) return;
        listener.onVisibleRegionChanged(
          MapCamera(
            target: Coordinate(
              latitude: position.target.latitude,
              longitude: position.target.longitude,
            ),
            zoom: position.zoom,
            bearing: position.bearing,
            tilt: position.tilt,
          ),
          LocationBounds(
            south: bounds.southwest.latitude,
            north: bounds.northeast.latitude,
            west: bounds.southwest.longitude,
            east: bounds.northeast.longitude,
          ),
        );
      } catch (error, stack) {
        if (!context.mounted || request != visibleRegionRequest.value) return;
        logger.w('地図の表示範囲を取得できませんでした', error: error, stackTrace: stack);
        listener.onVisibleRegionError();
      }
    }

    final boundsRetry = viewport?.boundsRetry ?? 0;
    final lastMapSize = useRef(mapSize);
    useEffect(() {
      final resized = lastMapSize.value != mapSize;
      lastMapSize.value = mapSize;
      if (viewport != null && (resized || boundsRetry > 0)) {
        final request = ++visibleRegionRequest.value;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!context.mounted ||
              cameraMoving.value ||
              request != visibleRegionRequest.value) {
            return;
          }
          final controller = mapController.value;
          if (controller == null) return;
          if (resized) viewport!.onCameraMoveStarted();
          unawaited(reportVisibleRegion(controller));
        });
      }
      return null;
    }, [mapSize, boundsRetry]);

    Future<void> moveToCurrentLocation() async {
      final coordinate = await getCurrentLocation();
      if (coordinate != null) {
        animateToPosition(LatLng(coordinate.latitude, coordinate.longitude));
      }
    }

    Future<void> handleSearchedLocationSelected(
      LocationCandidateDto candidate,
    ) async {
      final coordinate = candidate.coordinate;
      animateToPosition(LatLng(coordinate.latitude, coordinate.longitude));
      onSearchedLocationSelected?.call(candidate);
    }

    void handleMapCreated(GoogleMapController controller) {
      mapController.value = controller;
      if (viewport != null) {
        unawaited(reportVisibleRegion(controller));
        return;
      }
      final initialSelectedLocation =
          selectedLocationState.value ?? selectedLocation ?? focusedLocation;
      if (initialSelectedLocation != null) {
        animateToPosition(
          LatLng(
            initialSelectedLocation.latitude,
            initialSelectedLocation.longitude,
          ),
        );
      }
    }

    void handleMapLongPress(LatLng position) {
      onMapLongTapped?.call(
        Coordinate(latitude: position.latitude, longitude: position.longitude),
      );
    }

    void hideLocationDetailBottomSheet() {
      isBottomSheetVisible.value = false;
      selectedLocationState.value = null;
    }

    useEffect(() {
      if (pinOutside) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!context.mounted ||
              selectedLocationState.value != selected ||
              cameraMoving.value) {
            return;
          }
          hideLocationDetailBottomSheet();
          viewport?.onPinHidden?.call();
        });
      }
      return null;
    }, [pinOutside, selected]);

    void handleLocationTapped(LocationDto location) {
      onLocationTapped?.call(location);
      selectedLocationState.value = location;
      isBottomSheetVisible.value = true;
    }

    void moveSelectedLocationBy(int offset) {
      final current = selectedLocationState.value;
      if (current == null || navigationLocations.length < 2) {
        return;
      }

      final currentIndex = navigationLocations.indexWhere(
        (location) => _hasSameCoordinate(location, current),
      );
      if (currentIndex == -1) {
        return;
      }

      final nextIndex = (currentIndex + offset) % navigationLocations.length;
      final nextLocation =
          navigationLocations[nextIndex < 0
              ? nextIndex + navigationLocations.length
              : nextIndex];
      handleLocationTapped(nextLocation);
      if (viewport == null) {
        animateToPosition(
          LatLng(nextLocation.latitude, nextLocation.longitude),
        );
      }
    }

    void moveToPreviousLocation() => moveSelectedLocationBy(-1);

    void moveToNextLocation() => moveSelectedLocationBy(1);

    useEffect(() {
      if (focusedLocation != null &&
          focusedLocation != previousFocusedLocation.value) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final location = focusedLocation!;
          animateToPosition(LatLng(location.latitude, location.longitude));
        });
      }
      previousFocusedLocation.value = focusedLocation;
      return null;
    }, [focusedLocation]);

    useEffect(() {
      if (selectedLocation != null &&
          selectedLocation != previousSelectedLocation.value) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final location = selectedLocation!;
          handleLocationTapped(location);
          animateToPosition(LatLng(location.latitude, location.longitude));
        });
      }
      previousSelectedLocation.value = selectedLocation;
      return null;
    }, [selectedLocation]);

    Set<Marker> buildLocations() {
      return (visibleLocations ?? distinctLocations)
          .map(
            (location) => Marker(
              markerId: MarkerId(location.id),
              position: LatLng(location.latitude, location.longitude),
              icon: markerIconFor(
                location: location,
                grayMarkerIcon: grayMarkerIcon.data,
              ),
              onTap: () => handleLocationTapped(location),
            ),
          )
          .toSet();
    }

    Widget buildGoogleMap() {
      return GoogleMap(
        style: Theme.of(context).brightness == Brightness.dark
            ? _darkMapStyle
            : null,
        onMapCreated: handleMapCreated,
        initialCameraPosition: initialPosition,
        markers: buildLocations(),
        onLongPress: handleMapLongPress,
        myLocationEnabled: true,
        myLocationButtonEnabled: false,
        compassEnabled: false,
        onCameraMoveStarted: viewport == null
            ? null
            : () {
                cameraMoving.value = true;
                visibleRegionRequest.value++;
                viewport!.onCameraMoveStarted();
              },
        onCameraIdle: viewport == null
            ? null
            : () {
                cameraMoving.value = false;
                settledCameraPosition.value =
                    cameraPosition.value ?? initialPosition;
                final controller = mapController.value;
                if (controller != null) {
                  unawaited(reportVisibleRegion(controller));
                }
              },
        onCameraMove: (position) {
          cameraPosition.value = position;
          compassBearing.value = position.bearing;
        },
      );
    }

    Widget buildTopContent() {
      final overlay = topLeadingOverlay;
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: double.infinity,
              child: searchBarBuilder(handleSearchedLocationSelected),
            ),
            if (overlay != null) ...[const SizedBox(height: 8), overlay],
          ],
        ),
      );
    }

    Future<void> resetBearing() async {
      final position = cameraPosition.value ?? initialPosition;
      await mapController.value?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: position.target,
            zoom: position.zoom,
            tilt: position.tilt,
          ),
        ),
      );
    }

    Widget buildMapButtons() {
      const buttonSize = 56.0;
      const buttonSpacing = 12.0;
      return LayoutBuilder(
        builder: (context, constraints) {
          return Align(
            alignment: Alignment.bottomRight,
            child: Padding(
              padding: const EdgeInsets.only(right: 4),
              child: ValueListenableBuilder<double>(
                valueListenable: compassBearing,
                builder: (context, bearing, child) {
                  final showCompass = bearing % 360 != 0;
                  final buttonsHeight = showCompass
                      ? buttonSize * 2 + buttonSpacing
                      : buttonSize;
                  final bottomPadding = math.min(
                    112.0,
                    math.max(0.0, constraints.maxHeight - buttonsHeight),
                  );
                  return Padding(
                    padding: EdgeInsets.only(bottom: bottomPadding),
                    child: SingleChildScrollView(
                      primary: false,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (showCompass)
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: buttonSpacing,
                              ),
                              child: SizedBox.square(
                                dimension: buttonSize,
                                child: FloatingActionButton(
                                  heroTag: 'map_compass_fab',
                                  tooltip: '北向きに戻す',
                                  onPressed: resetBearing,
                                  child: Transform.rotate(
                                    key: const Key('map_compass_needle'),
                                    angle: -bearing * math.pi / 180,
                                    child: const CustomPaint(
                                      size: Size(24, 32),
                                      painter: _CompassNeedlePainter(),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          SizedBox.square(
                            dimension: buttonSize,
                            child: FloatingActionButton(
                              heroTag: 'my_location_fab',
                              onPressed: moveToCurrentLocation,
                              child: const Icon(Icons.my_location),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      );
    }

    Widget buildBottomSheet() {
      if (!isBottomSheetVisible.value ||
          selectedLocationState.value == null ||
          pinOutside) {
        return const SizedBox.shrink();
      }

      final hasMultipleNavigationTargets =
          navigationLocations.length >= 2 &&
          navigationLocations.any(
            (location) =>
                _hasSameCoordinate(location, selectedLocationState.value!),
          );
      return locationDetailBuilder(
        selectedLocationState.value!,
        hideLocationDetailBottomSheet,
        onPreviousLocation: hasMultipleNavigationTargets
            ? moveToPreviousLocation
            : null,
        onNextLocation: hasMultipleNavigationTargets
            ? moveToNextLocation
            : null,
      );
    }

    return Container(
      key: const Key('map_view'),
      child: Stack(
        children: [
          buildGoogleMap(),
          Positioned.fill(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: SingleChildScrollView(
                    primary: false,
                    child: buildTopContent(),
                  ),
                ),
                Expanded(child: buildMapButtons()),
              ],
            ),
          ),
          if (emptyOverlay != null &&
              !cameraMoving.value &&
              visibleLocations?.isEmpty == true)
            emptyOverlay,
          buildBottomSheet(),
        ],
      ),
    );
  }

  BitmapDescriptor markerIconFor({
    required LocationDto location,
    required BitmapDescriptor? grayMarkerIcon,
  }) {
    if (!highlightSelectedLocation || selectedLocation?.id == location.id) {
      return BitmapDescriptor.defaultMarker;
    }
    return grayMarkerIcon ?? grayLocationMarkerIcon;
  }
}

class _CompassNeedlePainter extends CustomPainter {
  const _CompassNeedlePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final north = Path()
      ..moveTo(center.dx, 0)
      ..lineTo(size.width, center.dy)
      ..lineTo(0, center.dy)
      ..close();
    final south = Path()
      ..moveTo(center.dx, size.height)
      ..lineTo(0, center.dy)
      ..lineTo(size.width, center.dy)
      ..close();
    canvas.drawPath(north, Paint()..color = Colors.red);
    canvas.drawPath(south, Paint()..color = Colors.grey);
  }

  @override
  bool shouldRepaint(_CompassNeedlePainter oldDelegate) => false;
}

List<LocationDto> _uniqueLocationsByCoordinate(List<LocationDto> locations) {
  final uniqueLocations = <LocationDto>[];
  final coordinateKeys = <String>{};

  for (final location in locations) {
    final key = '${location.latitude},${location.longitude}';
    if (coordinateKeys.add(key)) {
      uniqueLocations.add(location);
    }
  }

  return uniqueLocations;
}

Future<List<LocationDto>> _locationsOnScreen(
  GoogleMapController controller,
  Size size,
  List<LocationDto> locations,
) async {
  final points = await Future.wait([
    for (final location in locations)
      controller.getScreenCoordinate(
        LatLng(location.latitude, location.longitude),
      ),
  ]);
  return [
    for (var index = 0; index < points.length; index++)
      if (points[index].x >= 0 &&
          points[index].x < size.width &&
          points[index].y >= 0 &&
          points[index].y < size.height)
        locations[index],
  ];
}

bool _hasSameCoordinate(LocationDto left, LocationDto right) {
  return left.latitude == right.latitude && left.longitude == right.longitude;
}

final grayLocationMarkerIcon = BitmapDescriptor.bytes(
  base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAACAAAAAgCAYAAABzenr0AAAALElEQVR4nO3OoQEAAAwCIJ/2/u0MC4FO2t5SBAQEBAQEBAQEBAQEBAQE1oEHzUh4iPhXaT4AAAAASUVORK5CYII=',
  ),
  width: 32,
  height: 32,
);

Future<BitmapDescriptor> createGrayMarkerIcon() async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final fillPaint = Paint()..color = Colors.grey.shade600;
  final borderPaint = Paint()
    ..color = Colors.white
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3;

  final path = Path()
    ..moveTo(24, 46)
    ..cubicTo(19, 37, 10, 30, 10, 20)
    ..cubicTo(10, 10, 16, 4, 24, 4)
    ..cubicTo(32, 4, 38, 10, 38, 20)
    ..cubicTo(38, 30, 29, 37, 24, 46)
    ..close();
  canvas.drawPath(path, fillPaint);
  canvas.drawPath(path, borderPaint);
  canvas.drawCircle(const Offset(24, 20), 6, Paint()..color = Colors.white);

  final image = await recorder.endRecording().toImage(48, 48);
  final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
  return BitmapDescriptor.bytes(
    Uint8List.view(byteData!.buffer),
    width: 32,
    height: 32,
  );
}

const _darkMapStyle = '''[
  {"elementType":"geometry","stylers":[{"color":"#202124"}]},
  {"elementType":"labels.text.fill","stylers":[{"color":"#e8eaed"}]},
  {"elementType":"labels.text.stroke","stylers":[{"color":"#202124"}]},
  {"featureType":"road","elementType":"geometry","stylers":[{"color":"#3c4043"}]},
  {"featureType":"road.highway","elementType":"geometry","stylers":[{"color":"#5f6368"}]},
  {"featureType":"water","elementType":"geometry","stylers":[{"color":"#172f43"}]},
  {"featureType":"poi.park","elementType":"geometry","stylers":[{"color":"#263c32"}]}
]''';
