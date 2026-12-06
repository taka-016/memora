import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memora/application/dtos/trip/location_dto.dart';
import 'package:memora/application/usecases/trip/get_map_trip_summaries_usecase.dart';
import 'package:memora/application/usecases/trip/map_visit_locations.dart';
import 'package:memora/composition_root/providers/app_providers.dart';
import 'package:memora/composition_root/providers/trip_providers.dart';
import 'package:memora/core/models/geographic_bounds.dart';
import 'package:memora/presentation/notifiers/member/current_member_notifier.dart';
import 'package:memora/presentation/shared/map_views/map_viewport.dart';

typedef MapTripChange = ({
  String groupId,
  String tripId,
  bool Function(GeographicBounds) affects,
});

final _mapCameraPositionsProvider = Provider<Map<String, MapCameraPosition>>((
  ref,
) {
  ref.watch(
    currentMemberNotifierProvider.select(
      (state) => (state.member?.id, state.member?.accountId),
    ),
  );
  return {};
});

final mapVisitSessionProvider = Provider.autoDispose<MapVisitSession>((ref) {
  final session = MapVisitSession(
    MapVisitLocations(
      now: ref.watch(appClockProvider).now,
      fetch: (groupId, area) =>
          ref.read(getLocationsInAreaUsecaseProvider).execute(groupId, area),
    ),
    ref.watch(getMapTripSummariesUsecaseProvider),
    ref.watch(_mapCameraPositionsProvider),
  );
  ref.onDispose(session.dispose);
  return session;
});

class MapVisitSession {
  MapVisitSession(this.locations, this.summaries, this.cameraPositions);

  final MapVisitLocations locations;
  final GetMapTripSummariesUsecase summaries;
  final Map<String, MapCameraPosition> cameraPositions;
  final _changes = StreamController<MapTripChange>.broadcast();
  Stream<MapTripChange> get changes => _changes.stream;

  void invalidateTrip(
    String groupId,
    String tripId,
    Iterable<LocationDto> updatedLocations,
  ) {
    if (_changes.isClosed) return;
    summaries.invalidateTrip(groupId, tripId);
    final affects = locations.invalidateTrip(
      groupId,
      tripId,
      updatedLocations.map((location) => location.coordinate),
    );
    _changes.add((groupId: groupId, tripId: tripId, affects: affects));
  }

  void dispose() {
    locations.dispose();
    unawaited(_changes.close());
  }
}
