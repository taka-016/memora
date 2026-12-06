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

final mapVisitSessionProvider = Provider<MapVisitSession>((ref) {
  ref.watch(
    currentMemberNotifierProvider.select(
      (state) => (state.member?.id, state.member?.accountId),
    ),
  );
  final session = MapVisitSession(
    MapVisitLocations(
      now: ref.watch(appClockProvider).now,
      fetch: (groupId, area) =>
          ref.read(getLocationsInAreaUsecaseProvider).execute(groupId, area),
    ),
    () => ref.read(getMapTripSummariesUsecaseProvider.exists)
        ? ref.read(getMapTripSummariesUsecaseProvider)
        : null,
  );
  ref.onDispose(session.dispose);
  return session;
});

class MapVisitSession {
  MapVisitSession(this.locations, this._getSummaries);

  final MapVisitLocations locations;
  final GetMapTripSummariesUsecase? Function() _getSummaries;
  final cameraPositions = <String, MapCameraPosition>{};
  final _changes = StreamController<MapTripChange>.broadcast();
  Stream<MapTripChange> get changes => _changes.stream;

  void invalidateTrip(
    String groupId,
    String tripId,
    Iterable<LocationDto> updatedLocations,
  ) {
    if (_changes.isClosed) return;
    _getSummaries()?.invalidateTrip(groupId, tripId);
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
