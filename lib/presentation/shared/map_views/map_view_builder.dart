import 'package:memora/presentation/shared/map_views/map_viewport.dart';
import 'package:material_ui/material_ui.dart';
import 'package:memora/application/dtos/location/location_candidate_dto.dart';
import 'package:memora/application/dtos/trip/location_dto.dart';
import 'package:memora/core/models/coordinate.dart';

typedef LocationDetailBuilder = Widget Function(
  LocationDto location,
  VoidCallback onClose, {
  VoidCallback? onPreviousLocation,
  VoidCallback? onNextLocation,
});

abstract class MapViewBuilder {
  Widget createMapView({
    required List<LocationDto> locations,
    MapViewport? viewport,
    ValueChanged<Coordinate>? onMapLongTapped,
    ValueChanged<LocationCandidateDto>? onSearchedLocationSelected,
    ValueChanged<LocationDto>? onLocationTapped,
    LocationDto? selectedLocation,
    LocationDto? focusedLocation,
    Widget? topLeadingOverlay,
    bool highlightSelectedLocation = false,
    LocationDetailBuilder? locationDetailBuilder,
    double? locationDetailBottomSheetHeight,
    DateTime? tripStartDate,
    bool isReadOnly = false,
  });
}
