import 'package:memora/presentation/shared/map_views/map_viewport.dart';
import 'package:material_ui/material_ui.dart';
import 'package:memora/application/dtos/location/location_candidate_dto.dart';
import 'package:memora/application/dtos/trip/location_dto.dart';
import 'package:memora/presentation/shared/map_views/map_view_builder.dart';
import 'package:memora/core/models/coordinate.dart';
import 'package:memora/presentation/shared/map_views/location_map_view.dart';

class GoogleMapViewBuilder implements MapViewBuilder {
  const GoogleMapViewBuilder();

  @override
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
  }) {
    return LocationMapView(
      locations: locations,
      viewport: viewport,
      onMapLongTapped: onMapLongTapped,
      onSearchedLocationSelected: onSearchedLocationSelected,
      onLocationTapped: onLocationTapped,
      selectedLocation: selectedLocation,
      focusedLocation: focusedLocation,
      topLeadingOverlay: topLeadingOverlay,
      highlightSelectedLocation: highlightSelectedLocation,
      locationDetailBuilder: locationDetailBuilder,
      locationDetailBottomSheetHeight: locationDetailBottomSheetHeight,
      tripStartDate: tripStartDate,
      isReadOnly: isReadOnly,
    );
  }
}
