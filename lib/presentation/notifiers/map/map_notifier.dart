import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memora/application/dtos/group/group_dto.dart';
import 'package:memora/application/dtos/member/member_dto.dart';
import 'package:memora/application/dtos/trip/location_dto.dart';
import 'package:memora/application/dtos/trip/trip_entry_dto.dart';
import 'package:memora/composition_root/providers/group_providers.dart';
import 'package:memora/composition_root/providers/location_providers.dart';
import 'package:memora/composition_root/providers/startup_common_data_providers.dart';
import 'package:memora/composition_root/providers/trip_providers.dart';
import 'package:memora/presentation/notifiers/startup/startup_common_data_notifier.dart';
import 'package:memora/core/app_logger.dart';
import 'package:memora/core/models/coordinate.dart';
import 'package:memora/core/models/geographic_bounds.dart';
import 'package:memora/presentation/features/trip/trip_entry_mutation_coordinator.dart';
import 'package:memora/presentation/notifiers/map/map_state.dart';
import 'package:memora/presentation/notifiers/map/map_visit_session.dart';
import 'package:memora/presentation/shared/map_views/map_viewport.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

export 'map_state.dart';
part 'map_notifier.g.dart';

@riverpod
class MapNotifier extends _$MapNotifier {
  int _groupRequest = 0;
  int _locationRequest = 0;
  int _pinRequest = 0;
  GeographicBounds? _viewport;
  bool _refreshOnNextViewport = false;

  @override
  MapState build(MemberDto currentMember) {
    final session = ref.watch(mapVisitSessionProvider);
    if (_usesCommonData) {
      ref.listen(
        startupCommonDataNotifierProvider.select((value) => value.data.groups),
        (_, groups) {
          if (groups != null) unawaited(_applyGroups(groups));
        },
      );
    }
    _viewport = null;
    _refreshOnNextViewport = false;
    final request = ++_groupRequest;
    _locationRequest++;
    _pinRequest++;
    Future.microtask(() {
      if (ref.mounted && _groupRequest == request) unawaited(loadGroups());
    });

    final subscription = session.changes.listen(_onTripChanged);
    ref.onDispose(() => unawaited(subscription.cancel()));
    return const MapState();
  }

  bool get _usesCommonData =>
      ref.read(startupCommonDataNotifierProvider.exists) &&
      ref.read(startupCommonDataOwnerProvider) != null;

  Future<void> _applyGroups(List<GroupDto> groups) async {
    final selected = groups
        .where((group) => group.id == state.selectedGroup?.id)
        .firstOrNull;
    if (selected != null) {
      state = state.copyWith(
        groups: groups,
        selectedGroup: selected,
        groupsStatus: MapLoadStatus.success,
      );
      return;
    }
    _groupRequest++;
    _locationRequest++;
    _pinRequest++;
    _viewport = null;
    _refreshOnNextViewport = false;
    state = MapState(groups: groups, groupsStatus: MapLoadStatus.success);
    if (groups.length == 1) await selectGroup(groups.single);
  }

  Future<void> loadGroups() async {
    if (state.groupsStatus == MapLoadStatus.loading) return;
    final request = _groupRequest;
    state = state.copyWith(groupsStatus: MapLoadStatus.loading);
    try {
      final groups = _usesCommonData
          ? await ref
                .read(startupCommonDataNotifierProvider.notifier)
                .availableGroups()
          : await ref
                .read(getGroupsWithMembersUsecaseProvider)
                .execute(currentMember);
      if (!ref.mounted || _groupRequest != request) return;
      await _applyGroups(groups);
    } catch (error, stack) {
      if (!ref.mounted || _groupRequest != request) return;
      logger.w('地図のグループ取得に失敗しました', error: error, stackTrace: stack);
      state = state.copyWith(groupsStatus: MapLoadStatus.error);
    }
  }

  Future<void> selectGroup(GroupDto group) async {
    if (state.selectedGroup?.id == group.id) return;
    final request = ++_groupRequest;
    _locationRequest++;
    _pinRequest++;
    _viewport = null;
    _refreshOnNextViewport = false;
    final previous = ref
        .read(mapVisitSessionProvider)
        .cameraPositions[group.id];
    state = MapState(
      groups: state.groups,
      groupsStatus: state.groupsStatus,
      selectedGroup: group,
      initialPosition: previous,
      isPreparingCamera: previous == null,
    );
    if (previous != null) return;
    Coordinate? coordinate;
    try {
      final location = await ref
          .read(getLatestTripLocationUsecaseProvider)
          .execute(group.id);
      coordinate = location?.coordinate;
    } catch (error, stack) {
      if (!ref.mounted || request != _groupRequest) return;
      logger.w('地図の初期位置取得に失敗しました', error: error, stackTrace: stack);
    }
    if (!ref.mounted || request != _groupRequest) return;
    if (coordinate == null) {
      try {
        coordinate = await ref
            .read(getCurrentLocationUsecaseProvider)
            .executeIfPermitted();
      } catch (_) {
        // 現在地を取得できない場合の初期位置は地図が決める。
      }
    }
    if (!ref.mounted || request != _groupRequest) return;
    state = state.copyWith(
      isPreparingCamera: false,
      initialPosition: coordinate == null
          ? null
          : (target: coordinate, zoom: 15.0, bearing: 0.0, tilt: 0.0),
    );
  }

  void cameraMoveStarted(String groupId) {
    if (!_showsGroup(groupId)) return;
    _viewport = null;
    _locationRequest++;
    state = state.copyWith(locationsStatus: MapLoadStatus.initial);
  }

  void viewportReadFailed(String groupId) {
    if (!_showsGroup(groupId)) return;
    state = state.copyWith(locationsStatus: MapLoadStatus.error);
  }

  Future<void> showViewport(
    String groupId,
    GeographicBounds bounds,
    MapCameraPosition position,
  ) async {
    if (!_showsGroup(groupId)) return;
    ref.read(mapVisitSessionProvider).cameraPositions[groupId] = position;
    final previous = _viewport;
    _viewport = bounds;
    if (previous == bounds &&
        (state.locationsStatus == MapLoadStatus.loading ||
            state.locationsStatus == MapLoadStatus.success)) {
      return;
    }
    final pin = state.pin;
    if (pin != null && !bounds.contains(pin)) closeLocation();
    state = state.copyWith(
      locations: state.locations
          .where((location) => bounds.contains(location.coordinate))
          .toList(),
    );
    final refresh = _refreshOnNextViewport;
    _refreshOnNextViewport = false;
    await _loadLocations(groupId, bounds, refresh: refresh);
  }

  Future<void> reloadLocations() async {
    final groupId = state.selectedGroup?.id;
    final bounds = _viewport;
    if (groupId == null || state.isLoading) return;
    if (bounds == null) {
      _refreshOnNextViewport = true;
      state = state.copyWith(
        viewportReadRequest: state.viewportReadRequest + 1,
      );
      return;
    }
    await _loadLocations(groupId, bounds, refresh: true);
  }

  Future<void> openLocation(LocationDto location) async {
    if (!_showsGroup(location.groupId) ||
        !state.locations.any(
          (item) => item.coordinate == location.coordinate,
        )) {
      return;
    }
    final pin = location.coordinate;
    if (state.pin != pin) {
      state = state.copyWith(
        pin: pin,
        trips: const [],
        tripsStatus: MapLoadStatus.initial,
      );
    }
    await _loadPin(location.groupId, pin);
  }

  void closeLocation() {
    _pinRequest++;
    state = state.copyWith(
      clearPin: true,
      trips: const [],
      tripsStatus: MapLoadStatus.initial,
    );
  }

  Future<bool> updateTripEntry(TripEntryDto tripEntry) async {
    final keepAlive = ref.keepAlive();
    try {
      await ref
          .read(tripEntryMutationCoordinatorProvider)
          .updateTripEntry(tripEntry);
      return ref.mounted;
    } finally {
      keepAlive.close();
    }
  }

  Future<void> _loadLocations(
    String groupId,
    GeographicBounds bounds, {
    bool refresh = false,
  }) async {
    final request = ++_locationRequest;
    state = state.copyWith(locationsStatus: MapLoadStatus.loading);
    final session = ref.read(mapVisitSessionProvider);
    if (refresh) session.summaries.invalidateGroup(groupId);
    final result = await session.locations.load(
      groupId,
      bounds,
      refresh: refresh,
      canRetry: () => ref.mounted && _locationRequest == request,
    );
    if (!ref.mounted || _locationRequest != request) return;
    state = state.copyWith(
      locations: result.locations,
      locationsStatus: result.isComplete
          ? MapLoadStatus.success
          : MapLoadStatus.error,
    );
    final pin = state.pin;
    if (pin != null) {
      if (result.locations.any((location) => location.coordinate == pin)) {
        await _loadPin(groupId, pin);
      } else {
        closeLocation();
      }
    }
  }

  Future<void> _loadPin(String groupId, Coordinate pin) async {
    final request = ++_pinRequest;
    final tripIds = _tripIdsAt(pin);
    if (tripIds.isEmpty) return;
    state = state.copyWith(tripsStatus: MapLoadStatus.loading);
    try {
      final trips = await ref
          .read(mapVisitSessionProvider)
          .summaries
          .execute(groupId, tripIds);
      if (!ref.mounted || _pinRequest != request) return;
      state = state.copyWith(trips: trips, tripsStatus: MapLoadStatus.success);
    } catch (error, stack) {
      if (!ref.mounted || _pinRequest != request) return;
      logger.w('地図の旅行概要取得に失敗しました', error: error, stackTrace: stack);
      state = state.copyWith(tripsStatus: MapLoadStatus.error);
    }
  }

  Set<String> _tripIdsAt(Coordinate pin) => {
    for (final location in state.locations)
      if (location.coordinate == pin) location.tripId,
  };

  bool _showsGroup(String groupId) =>
      ref.mounted && state.selectedGroup?.id == groupId;

  void _onTripChanged(MapTripChange change) {
    if (!_showsGroup(change.groupId)) return;
    final pin = state.pin;
    if (pin != null && _tripIdsAt(pin).contains(change.tripId)) {
      _pinRequest++;
      state = state.copyWith(
        trips: const [],
        tripsStatus: MapLoadStatus.loading,
      );
    }
    final viewport = _viewport;
    if (viewport != null && change.affects(viewport)) {
      unawaited(_loadLocations(change.groupId, viewport));
    }
  }
}
