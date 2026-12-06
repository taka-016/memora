import 'package:equatable/equatable.dart';
import 'package:memora/application/dtos/group/group_dto.dart';
import 'package:memora/application/dtos/trip/location_dto.dart';
import 'package:memora/application/dtos/trip/trip_entry_dto.dart';
import 'package:memora/core/models/coordinate.dart';
import 'package:memora/presentation/shared/map_views/map_viewport.dart';

enum MapLoadStatus { initial, loading, success, error }

class MapState extends Equatable {
  const MapState({
    this.groups = const [],
    this.selectedGroup,
    this.initialPosition,
    this.isPreparingCamera = false,
    this.viewportReadRequest = 0,
    this.locations = const [],
    this.groupsStatus = MapLoadStatus.initial,
    this.locationsStatus = MapLoadStatus.initial,
    this.pin,
    this.trips = const [],
    this.tripsStatus = MapLoadStatus.initial,
  });

  final List<GroupDto> groups;
  final GroupDto? selectedGroup;
  final MapCameraPosition? initialPosition;
  final bool isPreparingCamera;
  final int viewportReadRequest;
  final List<LocationDto> locations;
  final MapLoadStatus groupsStatus;
  final MapLoadStatus locationsStatus;
  final Coordinate? pin;
  final List<TripEntryDto> trips;
  final MapLoadStatus tripsStatus;

  bool get isLoading =>
      isPreparingCamera || locationsStatus == MapLoadStatus.loading;

  MapState copyWith({
    List<GroupDto>? groups,
    GroupDto? selectedGroup,
    MapCameraPosition? initialPosition,
    bool? isPreparingCamera,
    int? viewportReadRequest,
    List<LocationDto>? locations,
    MapLoadStatus? groupsStatus,
    MapLoadStatus? locationsStatus,
    Coordinate? pin,
    bool clearPin = false,
    List<TripEntryDto>? trips,
    MapLoadStatus? tripsStatus,
  }) => MapState(
    groups: groups ?? this.groups,
    selectedGroup: selectedGroup ?? this.selectedGroup,
    initialPosition: initialPosition ?? this.initialPosition,
    isPreparingCamera: isPreparingCamera ?? this.isPreparingCamera,
    viewportReadRequest: viewportReadRequest ?? this.viewportReadRequest,
    locations: locations ?? this.locations,
    groupsStatus: groupsStatus ?? this.groupsStatus,
    locationsStatus: locationsStatus ?? this.locationsStatus,
    pin: clearPin ? null : pin ?? this.pin,
    trips: trips ?? this.trips,
    tripsStatus: tripsStatus ?? this.tripsStatus,
  );

  @override
  List<Object?> get props => [
    groups,
    selectedGroup,
    initialPosition,
    isPreparingCamera,
    viewportReadRequest,
    locations,
    groupsStatus,
    locationsStatus,
    pin,
    trips,
    tripsStatus,
  ];
}
