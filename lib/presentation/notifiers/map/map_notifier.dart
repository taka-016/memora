import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:memora/application/dtos/group/group_dto.dart';
import 'package:memora/application/dtos/member/member_dto.dart';
import 'package:memora/application/dtos/trip/location_bounds.dart';
import 'package:memora/application/dtos/trip/location_dto.dart';
import 'package:memora/composition_root/providers/group_providers.dart';
import 'package:memora/core/app_logger.dart';
import 'package:memora/presentation/notifiers/map/map_session_provider.dart';
import 'package:memora/presentation/notifiers/map/map_state.dart';
import 'package:memora/presentation/shared/map_views/map_viewport.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

export 'map_state.dart';

part 'map_notifier.g.dart';

@riverpod
class MapNotifier extends _$MapNotifier {
  late MapSession _session;
  LocationBounds? _bounds;
  var _moving = false;
  var _forceNextViewport = false;
  var _locationRequest = 0;
  var _pinRequest = 0;
  var _groupsRequest = 0;
  Set<String> _pinTripIds = {};
  var _pinNeedsRefresh = false;
  var _pinRevision = 0;

  @override
  MapState build(MemberDto currentMember) {
    _session = ref.watch(mapSessionProvider);
    final subscription = _session.changes.listen(_onTripChanged);
    ref.onDispose(() {
      _locationRequest++;
      _pinRequest++;
      _groupsRequest++;
      _bounds = null;
      _pinTripIds = {};
      _pinNeedsRefresh = false;
      _moving = false;
      _forceNextViewport = false;
      unawaited(subscription.cancel());
    });
    Future.microtask(() {
      if (ref.mounted) unawaited(loadGroups());
    });
    return const MapState();
  }

  Future<void> loadGroups() async {
    if (state.groupsStatus == MapLoadStatus.loading) return;
    final request = ++_groupsRequest;
    state = state.copyWith(groupsStatus: MapLoadStatus.loading);
    try {
      final groups = await ref
          .read(getGroupsWithMembersUsecaseProvider)
          .execute(currentMember);
      if (!ref.mounted || request != _groupsRequest) return;
      state = MapState(groups: groups, groupsStatus: MapLoadStatus.success);
      if (groups.length == 1) selectGroup(groups.single);
    } catch (error, stack) {
      if (!ref.mounted || request != _groupsRequest) return;
      logger.e('グループの取得に失敗しました', error: error, stackTrace: stack);
      state = state.copyWith(groupsStatus: MapLoadStatus.error);
    }
  }

  void selectGroup(GroupDto group) {
    if (!ref.mounted || state.selectedGroup?.id == group.id) return;
    _bounds = null;
    _moving = false;
    _forceNextViewport = false;
    _locationRequest++;
    _pinRequest++;
    _pinTripIds = {};
    _pinNeedsRefresh = false;
    state = MapState(
      groups: state.groups,
      groupsStatus: state.groupsStatus,
      selectedGroup: group,
      initialCamera: _session.cameras[group.id],
    );
  }

  void cameraMoving(String groupId) {
    if (!_isCurrentGroup(groupId)) return;
    _moving = true;
    _locationRequest++;
  }

  Future<void> showViewport(
    String groupId,
    MapCamera camera,
    LocationBounds bounds,
  ) async {
    if (!_isCurrentGroup(groupId)) return;
    _moving = false;
    _bounds = bounds;
    _session.cameras[groupId] = camera;
    final force = _forceNextViewport;
    _forceNextViewport = false;
    await _loadLocations(groupId, bounds, force: force);
  }

  void visibleRegionFailed(String groupId) {
    if (!_isCurrentGroup(groupId)) return;
    _moving = false;
    _bounds = null;
    _locationRequest++;
    state = state.copyWith(locationsStatus: MapLoadStatus.error);
  }

  Future<void> retryGroupData() async {
    final groupId = state.selectedGroup?.id;
    if (groupId == null || state.isGroupDataLoading || _moving) return;
    _session.clearSummaries(groupId);
    _invalidateOpenPin();
    final bounds = _bounds;
    if (bounds == null) {
      _forceNextViewport = true;
      state = state.copyWith(boundsRetry: state.boundsRetry + 1);
      return;
    }
    await _loadLocations(groupId, bounds, force: true);
  }

  Future<void> _loadLocations(
    String groupId,
    LocationBounds bounds, {
    bool force = false,
  }) async {
    final request = ++_locationRequest;
    final visible = state.locations
        .where(
          (location) => bounds.contains(location.latitude, location.longitude),
        )
        .toList();
    state = state.copyWith(
      locations: visible,
      locationsStatus: MapLoadStatus.loading,
    );
    final selectedPin = state.selectedPin;
    if (selectedPin != null &&
        !bounds.contains(selectedPin.latitude, selectedPin.longitude)) {
      closePin(groupId);
    }
    try {
      final locations = await _session.locations.load(
        groupId,
        bounds,
        force: force,
      );
      if (!_isCurrentGroup(groupId) || request != _locationRequest) return;
      state = state.copyWith(
        locations: List.unmodifiable(locations),
        locationsStatus: MapLoadStatus.success,
      );
      await _refreshOpenPin(groupId);
    } catch (error, stack) {
      if (!_isCurrentGroup(groupId) || request != _locationRequest) return;
      logger.e('訪問場所の取得に失敗しました', error: error, stackTrace: stack);
      state = state.copyWith(locationsStatus: MapLoadStatus.error);
      if (_pinNeedsRefresh) await _refreshOpenPin(groupId);
    }
  }

  Future<void> _refreshOpenPin(String groupId) async {
    final previous = state.selectedPin;
    if (previous == null) return;
    final matchingLocations = _locationsAt(previous);
    final current = matchingLocations.firstOrNull;
    if (current == null) {
      closePin(groupId);
      return;
    }
    final tripIds = matchingLocations
        .map((location) => location.tripId)
        .toSet();
    final sameTrips = setEquals(_pinTripIds, tripIds);
    if (!_pinNeedsRefresh &&
        sameTrips &&
        _pinRevision == _session.locations.revisionAt(groupId, current) &&
        state.tripsStatus == MapLoadStatus.loading) {
      state = state.copyWith(selectedPin: current);
    } else {
      await _loadPinTrips(groupId, current, tripIds, preserveTrips: sameTrips);
    }
  }

  Future<void> selectPin(String groupId, LocationDto pin) async {
    if (!_isCurrentGroup(groupId)) return;
    final tripIds = _tripsAt(pin);
    if (tripIds.isEmpty) return;
    await _loadPinTrips(groupId, pin, tripIds);
  }

  void closePin(String groupId) {
    if (!_isCurrentGroup(groupId)) return;
    _pinRequest++;
    _pinTripIds = {};
    _pinNeedsRefresh = false;
    state = state.copyWith(
      clearPin: true,
      trips: const [],
      tripsStatus: MapLoadStatus.initial,
    );
  }

  Future<void> retryPinTrips() async {
    final pin = state.selectedPin;
    final groupId = state.selectedGroup?.id;
    if (pin != null &&
        groupId != null &&
        state.tripsStatus == MapLoadStatus.error) {
      await _loadPinTrips(groupId, pin, _tripsAt(pin));
    }
  }

  Iterable<LocationDto> _locationsAt(LocationDto pin) => state.locations.where(
    (location) =>
        location.latitude == pin.latitude &&
        location.longitude == pin.longitude,
  );

  Set<String> _tripsAt(LocationDto pin) =>
      _locationsAt(pin).map((location) => location.tripId).toSet();

  Future<void> _loadPinTrips(
    String groupId,
    LocationDto pin,
    Set<String> tripIds, {
    bool preserveTrips = false,
  }) async {
    final request = ++_pinRequest;
    _pinTripIds = tripIds;
    _pinNeedsRefresh = false;
    _pinRevision = _session.locations.revisionAt(groupId, pin);
    final preserve =
        preserveTrips && state.tripsStatus == MapLoadStatus.success;
    state = state.copyWith(
      selectedPin: pin,
      trips: preserve ? state.trips : const [],
      tripsStatus: MapLoadStatus.loading,
    );
    try {
      final trips = await _session.loadSummaries(
        groupId,
        tripIds,
        minimumRevision: _pinRevision,
      );
      if (!_isCurrentGroup(groupId) || request != _pinRequest) return;
      state = state.copyWith(
        trips: List.unmodifiable(trips),
        tripsStatus: MapLoadStatus.success,
      );
    } catch (error, stack) {
      if (!_isCurrentGroup(groupId) || request != _pinRequest) return;
      logger.e('旅行概要の取得に失敗しました', error: error, stackTrace: stack);
      state = state.copyWith(tripsStatus: MapLoadStatus.error);
    }
  }

  void _onTripChanged(MapTripChange change) {
    if (!_isCurrentGroup(change.groupId)) return;
    final bounds = _bounds;
    final pinChanged = _pinTripIds.contains(change.tripId);
    if (pinChanged) _invalidateOpenPin();
    if (_moving) return;
    if (bounds != null && change.locations.overlaps(change.groupId, bounds)) {
      unawaited(_loadLocations(change.groupId, bounds));
    } else if (pinChanged) {
      unawaited(_refreshOpenPin(change.groupId));
    }
  }

  void _invalidateOpenPin() {
    if (state.selectedPin == null) return;
    _pinRequest++;
    _pinNeedsRefresh = true;
  }

  bool _isCurrentGroup(String groupId) =>
      ref.mounted && state.selectedGroup?.id == groupId;
}
