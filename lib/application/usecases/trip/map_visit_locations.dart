import 'package:memora/application/dtos/trip/location_dto.dart';
import 'package:memora/application/queries/trip/location_query_service.dart';
import 'package:memora/core/app_logger.dart';
import 'package:memora/core/models/coordinate.dart';
import 'package:memora/core/models/geographic_bounds.dart';

class MapVisitLocations {
  MapVisitLocations({required this._now, required this._fetch});

  static const cacheLifetime = Duration(minutes: 15);
  final DateTime Function() _now;
  final Future<MapVisitLocationsResult> Function(String, GeographicBounds)
  _fetch;
  final _groups = <String, _GroupLocations>{};
  bool _disposed = false;

  Future<MapVisitLocationsResult> load(
    String groupId,
    GeographicBounds viewport, {
    bool refresh = false,
    bool Function()? canRetry,
  }) async {
    final group = _groups.putIfAbsent(groupId, _GroupLocations.new);
    final cells = _visibleCells(viewport).toSet();
    if (refresh) group.expire(cells);

    while (!_disposed) {
      final now = _now();
      final requests = <_AreaRequest>{};
      final missing = <_Cell>{};
      for (final cell in cells) {
        if (group.cached[cell]?.expiresAt?.isAfter(now) == true) continue;
        final pending = group.pending[cell];
        if (pending == null) {
          missing.add(cell);
        } else {
          requests.add(pending);
        }
      }

      while (missing.isNotEmpty) {
        final (area, areaCells) = _takeRectangle(missing);
        final request = _AreaRequest();
        for (final cell in areaCells) {
          group.pending[cell] = request;
        }
        request.completed = _loadArea(groupId, group, area, areaCells, request);
        requests.add(request);
      }
      await Future.wait(requests.map((request) => request.completed));
      if (_disposed) break;
      if (requests.any((request) => request.invalidated.any(cells.contains))) {
        if (canRetry?.call() == false) break;
        continue;
      }

      final locations = <LocationDto>[];
      var complete = true;
      for (final cell in cells) {
        final cached = group.cached[cell];
        complete &= cached?.expiresAt != null;
        for (final location in cached?.locations ?? const <LocationDto>[]) {
          if (viewport.contains(location.coordinate)) locations.add(location);
        }
      }
      return (
        locations: List<LocationDto>.unmodifiable(locations),
        isComplete: complete,
      );
    }
    return (locations: const <LocationDto>[], isComplete: false);
  }

  bool Function(GeographicBounds) invalidateTrip(
    String groupId,
    String tripId,
    Iterable<Coordinate> coordinates,
  ) {
    final group = _groups[groupId];
    if (group == null) return (_) => false;
    final affected = {
      ...coordinates.map(_cellFor),
      for (final entry in group.cached.entries)
        if (entry.value.locations.any((location) => location.tripId == tripId))
          entry.key,
    };
    // 取得中の区画では、応答が返るまで変更前の訪問場所を特定できない。
    for (final request in group.pending.values.toSet()) {
      request.changedTrips.add(tripId);
    }
    group.invalidate(affected);
    return (viewport) => _visibleCells(viewport).any(affected.contains);
  }

  void dispose() {
    _disposed = true;
    _groups.clear();
  }

  Future<void> _loadArea(
    String groupId,
    _GroupLocations group,
    GeographicBounds area,
    List<_Cell> cells,
    _AreaRequest request,
  ) async {
    try {
      final result = await _fetch(groupId, area);
      if (_disposed) return;
      final expiresAt = result.isComplete ? _now().add(cacheLifetime) : null;
      final byCell = <_Cell, List<LocationDto>>{};
      for (final location in result.locations) {
        final cell = _cellFor(location.coordinate);
        (byCell[cell] ??= []).add(location);
      }
      for (final cell in cells) {
        if (group.pending[cell] != request) continue;
        final locations = byCell[cell] ?? const <LocationDto>[];
        if (locations.any(
          (location) => request.changedTrips.contains(location.tripId),
        )) {
          request.invalidated.add(cell);
          continue;
        }
        final previous = group.cached[cell];
        if (!result.isComplete && previous != null) {
          final partial = {
            for (final location in previous.locations) location.id: location,
            for (final location in locations) location.id: location,
          };
          group.cached[cell] = (
            locations: partial.values.toList(),
            expiresAt: null,
          );
        } else {
          group.cached[cell] = (locations: locations, expiresAt: expiresAt);
        }
      }
    } catch (error, stack) {
      logger.w('地図の訪問場所の取得に失敗しました', error: error, stackTrace: stack);
      for (final cell in cells) {
        if (group.pending[cell] != request) continue;
        final cached = group.cached[cell];
        if (cached != null) {
          group.cached[cell] = (locations: cached.locations, expiresAt: null);
        }
      }
    } finally {
      for (final cell in cells) {
        if (group.pending[cell] == request) group.pending.remove(cell);
      }
    }
  }
}

typedef _Cell = ({int latitude, int longitude});

_Cell _cellFor(Coordinate coordinate) => (
  latitude: coordinate.latitude.floor().clamp(-90, 89),
  longitude: coordinate.longitude.floor().clamp(-180, 179),
);

Iterable<_Cell> _visibleCells(GeographicBounds bounds) sync* {
  final south = bounds.south.floor().clamp(-90, 89);
  final north = bounds.north.floor().clamp(-90, 89);
  final west = bounds.west.floor().clamp(-180, 179);
  final east = bounds.east.floor().clamp(-180, 179);
  final longitudeRanges = bounds.west <= bounds.east
      ? [(west, east)]
      : [(west, 179), (-180, east)];
  for (final (first, last) in longitudeRanges) {
    for (var latitude = south; latitude <= north; latitude++) {
      for (var longitude = first; longitude <= last; longitude++) {
        yield (latitude: latitude, longitude: longitude);
      }
    }
  }
}

(GeographicBounds, List<_Cell>) _takeRectangle(Set<_Cell> missing) {
  final first = missing.first;
  final south = first.latitude;
  final west = first.longitude;
  var east = west + 1;
  while (missing.contains((latitude: south, longitude: east))) {
    east++;
  }

  bool containsRow(int latitude) {
    for (var longitude = west; longitude < east; longitude++) {
      if (!missing.contains((latitude: latitude, longitude: longitude))) {
        return false;
      }
    }
    return true;
  }

  var north = south + 1;
  while (containsRow(north)) {
    north++;
  }
  final cells = <_Cell>[];
  for (var latitude = south; latitude < north; latitude++) {
    for (var longitude = west; longitude < east; longitude++) {
      final cell = (latitude: latitude, longitude: longitude);
      cells.add(cell);
      missing.remove(cell);
    }
  }
  return (
    GeographicBounds(
      south: south.toDouble(),
      north: north.toDouble(),
      west: west.toDouble(),
      east: east.toDouble(),
    ),
    cells,
  );
}

class _GroupLocations {
  final cached =
      <_Cell, ({List<LocationDto> locations, DateTime? expiresAt})>{};
  final pending = <_Cell, _AreaRequest>{};

  void expire(Iterable<_Cell> cells) {
    for (final cell in cells) {
      final previous = cached[cell];
      if (previous != null) {
        cached[cell] = (locations: previous.locations, expiresAt: null);
      }
    }
  }

  void invalidate(Iterable<_Cell> cells) {
    for (final cell in cells) {
      cached.remove(cell);
      pending.remove(cell)?.invalidated.add(cell);
    }
  }
}

class _AreaRequest {
  late final Future<void> completed;
  final changedTrips = <String>{};
  final invalidated = <_Cell>{};
}
