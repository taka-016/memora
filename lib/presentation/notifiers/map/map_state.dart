import 'package:equatable/equatable.dart';
import 'package:memora/application/dtos/group/group_dto.dart';
import 'package:memora/application/dtos/trip/location_dto.dart';
import 'package:memora/application/dtos/trip/trip_entry_dto.dart';
import 'package:memora/presentation/shared/map_views/map_viewport.dart';

enum MapLoadStatus { initial, loading, success, error }

class MapState extends Equatable {
  const MapState({
    this.groups = const [],
    this.selectedGroup,
    this.initialCamera,
    this.locations = const [],
    this.selectedPin,
    this.trips = const [],
    this.groupsStatus = MapLoadStatus.initial,
    this.locationsStatus = MapLoadStatus.initial,
    this.tripsStatus = MapLoadStatus.initial,
    this.boundsRetry = 0,
  });

  final List<GroupDto> groups;
  final GroupDto? selectedGroup;
  final MapCamera? initialCamera;
  final List<LocationDto> locations;
  final LocationDto? selectedPin;
  final List<TripEntryDto> trips;
  final MapLoadStatus groupsStatus;
  final MapLoadStatus locationsStatus;
  final MapLoadStatus tripsStatus;
  final int boundsRetry;

  bool get isGroupDataLoading => locationsStatus == MapLoadStatus.loading;

  MapState copyWith({
    List<GroupDto>? groups,
    List<LocationDto>? locations,
    LocationDto? selectedPin,
    bool clearPin = false,
    List<TripEntryDto>? trips,
    MapLoadStatus? groupsStatus,
    MapLoadStatus? locationsStatus,
    MapLoadStatus? tripsStatus,
    int? boundsRetry,
  }) {
    return MapState(
      groups: groups ?? this.groups,
      selectedGroup: selectedGroup,
      initialCamera: initialCamera,
      locations: locations ?? this.locations,
      selectedPin: clearPin ? null : selectedPin ?? this.selectedPin,
      trips: trips ?? this.trips,
      groupsStatus: groupsStatus ?? this.groupsStatus,
      locationsStatus: locationsStatus ?? this.locationsStatus,
      tripsStatus: tripsStatus ?? this.tripsStatus,
      boundsRetry: boundsRetry ?? this.boundsRetry,
    );
  }

  @override
  List<Object?> get props => [
    groups,
    selectedGroup,
    initialCamera,
    locations,
    selectedPin,
    trips,
    groupsStatus,
    locationsStatus,
    tripsStatus,
    boundsRetry,
  ];
}
