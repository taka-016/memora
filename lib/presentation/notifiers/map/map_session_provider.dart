import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memora/application/dtos/trip/location_bounds.dart';
import 'package:memora/application/dtos/trip/location_dto.dart';
import 'package:memora/application/dtos/trip/trip_entry_dto.dart';
import 'package:memora/application/usecases/trip/map_location_cache.dart';
import 'package:memora/composition_root/providers/app_providers.dart';
import 'package:memora/composition_root/providers/trip_providers.dart';
import 'package:memora/presentation/notifiers/member/current_member_notifier.dart';
import 'package:memora/presentation/shared/map_views/map_viewport.dart';

final mapSessionProvider = Provider<MapSession>((ref) {
  ref.watch(currentMemberNotifierProvider.select((state) => state.member?.id));
  final session = MapSession(
    now: ref.watch(appClockProvider).now,
    fetchLocations: (groupId, bounds) =>
        ref.read(getLocationsInBoundsUsecaseProvider).execute(groupId, bounds),
    fetchSummaries: (groupId, ids) =>
        ref.read(getTripSummariesUsecaseProvider).execute(groupId, ids),
  );
  ref.onDispose(session.dispose);
  return session;
});

typedef MapTripChange = ({
  String groupId,
  String tripId,
  MapLocationChange locations,
});

class MapSession {
  MapSession({
    required DateTime Function() now,
    required Future<List<LocationDto>> Function(String, LocationBounds)
    fetchLocations,
    required this._fetchSummaries,
  }) : _now = now,
       locations = MapLocationCache(now: now, fetch: fetchLocations);

  static const _lifetime = Duration(minutes: 15);
  final MapLocationCache locations;
  final DateTime Function() _now;
  final Future<List<TripEntryDto>> Function(String, Set<String>)
  _fetchSummaries;
  final cameras = <String, MapCamera>{};
  final _summaries =
      <
        String,
        Map<String, ({TripEntryDto? trip, DateTime expiresAt, int revision})>
      >{};
  final _changes = StreamController<MapTripChange>.broadcast(sync: true);
  var _summaryGeneration = 0;

  Stream<MapTripChange> get changes => _changes.stream;

  Future<List<TripEntryDto>> loadSummaries(
    String groupId,
    Set<String> tripIds, {
    required int minimumRevision,
  }) async {
    if (tripIds.isEmpty) return const [];
    final cached = _summaries.putIfAbsent(groupId, () => {});
    final now = _now();
    final generation = _summaryGeneration;
    final revision = locations.refreshRevision;
    final found = <String, TripEntryDto?>{};
    for (final id in tripIds) {
      final entry = cached[id];
      if (entry != null &&
          entry.revision >= minimumRevision &&
          now.isBefore(entry.expiresAt)) {
        found[id] = entry.trip;
      }
    }
    final missing = tripIds.difference(found.keys.toSet());
    if (missing.isNotEmpty) {
      final trips = {
        for (final trip in await _fetchSummaries(groupId, missing))
          trip.id: trip,
      };
      final expiry = _now().add(_lifetime);
      for (final id in missing) {
        final trip = trips[id];
        found[id] = trip;
        if (generation == _summaryGeneration &&
            (cached[id]?.revision ?? 0) <= revision) {
          cached[id] = (trip: trip, expiresAt: expiry, revision: revision);
        }
      }
    }
    return found.values.nonNulls.toList()..sort(
      (a, b) =>
          (b.startDate ?? DateTime(0)).compareTo(a.startDate ?? DateTime(0)),
    );
  }

  void clearSummaries(String groupId) {
    _summaryGeneration++;
    _summaries.remove(groupId);
  }

  void tripChanged(
    String groupId,
    String tripId,
    List<LocationDto> updatedLocations,
  ) {
    _summaryGeneration++;
    _summaries[groupId]?.remove(tripId);
    _changes.add((
      groupId: groupId,
      tripId: tripId,
      locations: locations.invalidateTrip(groupId, tripId, updatedLocations),
    ));
  }

  void dispose() {
    unawaited(_changes.close());
  }
}
