import 'package:memora/application/dtos/trip/location_bounds.dart';
import 'package:memora/application/dtos/trip/location_dto.dart';

typedef _Cell = ({int row, int column});

class MapLocationCache {
  MapLocationCache({required this._now, required this._fetch});

  static const _lifetime = Duration(minutes: 15);
  final DateTime Function() _now;
  final Future<List<LocationDto>> Function(String, LocationBounds) _fetch;
  final _groups = <String, _GroupCache>{};
  var _refreshRevision = 0;

  int get refreshRevision => _refreshRevision;

  int revisionAt(String groupId, LocationDto location) =>
      _groups[groupId]?.loaded[_cellForLocation(location)]?.refreshRevision ??
      0;

  Future<List<LocationDto>> load(
    String groupId,
    LocationBounds bounds, {
    bool force = false,
  }) async {
    final group = _groups.putIfAbsent(groupId, _GroupCache.new);
    final cells = _cellsIn(bounds).toSet();
    final now = _now();
    for (final cell in cells) {
      final cached = group.loaded[cell];
      if (cached != null && !now.isBefore(cached.expiresAt)) {
        group.expired.add(cell);
        group.loaded.remove(cell);
      } else if (force) {
        group.loaded.remove(cell);
      }
      if (force) group.pending.remove(cell);
    }

    while (true) {
      final missing = cells.where((cell) => !group.loaded.containsKey(cell));
      final existing = missing
          .map((cell) => group.pending[cell])
          .nonNulls
          .toSet();
      final batches = _rectangles(
        missing.where((cell) => !group.pending.containsKey(cell)).toSet(),
      );
      if (existing.isEmpty && batches.isEmpty) break;
      await Future.wait([
        for (final batch in existing) batch.result,
        for (final region in batches) _start(groupId, group, region),
      ]);
    }

    return [
      for (final cell in cells)
        for (final location in group.loaded[cell]!.locations)
          if (bounds.contains(location.latitude, location.longitude)) location,
    ];
  }

  MapLocationChange invalidateTrip(
    String groupId,
    String tripId,
    Iterable<LocationDto> locations,
  ) {
    final cells = locations.map(_cellForLocation).toSet();
    final group = _groups[groupId];
    if (group != null) {
      cells.addAll(
        group.loaded.entries
            .where(
              (entry) => entry.value.locations.any(
                (location) => location.tripId == tripId,
              ),
            )
            .map((entry) => entry.key),
      );
      for (final pending in group.pending.values.toSet()) {
        pending.changedTrips.add(tripId);
      }
      for (final cell in cells) {
        group.loaded.remove(cell);
        group.pending.remove(cell);
      }
    }
    return MapLocationChange._(groupId, cells);
  }

  Future<void> _start(
    String groupId,
    _GroupCache group,
    LocationBounds region,
  ) {
    final cells = _cellsIn(region, includeUpperEdge: false).toList();
    final batch = _PendingBatch();
    for (final cell in cells) {
      group.pending[cell] = batch;
    }
    return batch.result = _fill(groupId, group, region, cells, batch);
  }

  Future<void> _fill(
    String groupId,
    _GroupCache group,
    LocationBounds region,
    List<_Cell> cells,
    _PendingBatch batch,
  ) async {
    try {
      final byCell = <_Cell, List<LocationDto>>{};
      for (final location in await _fetch(groupId, region)) {
        byCell.putIfAbsent(_cellForLocation(location), () => []).add(location);
      }
      final expiry = _now().add(_lifetime);
      for (final cell in cells) {
        final locations = byCell[cell] ?? const <LocationDto>[];
        if (identical(group.pending[cell], batch) &&
            !locations.any(
              (location) => batch.changedTrips.contains(location.tripId),
            )) {
          group.loaded[cell] = (
            locations: locations,
            expiresAt: expiry,
            refreshRevision: group.expired.remove(cell)
                ? ++_refreshRevision
                : 0,
          );
        }
      }
    } finally {
      for (final cell in cells) {
        if (identical(group.pending[cell], batch)) group.pending.remove(cell);
      }
    }
  }
}

class MapLocationChange {
  MapLocationChange._(this._groupId, this._cells);

  final String _groupId;
  final Set<_Cell> _cells;

  bool overlaps(String groupId, LocationBounds bounds) =>
      groupId == _groupId && _cellsIn(bounds).any(_cells.contains);
}

class _GroupCache {
  final loaded =
      <
        _Cell,
        ({DateTime expiresAt, List<LocationDto> locations, int refreshRevision})
      >{};
  final expired = <_Cell>{};
  final pending = <_Cell, _PendingBatch>{};
}

class _PendingBatch {
  late final Future<void> result;
  final changedTrips = <String>{};
}

_Cell _cellForLocation(LocationDto location) => (
  row: location.latitude.floor().clamp(-90, 89),
  column: location.longitude.floor().clamp(-180, 179),
);

Iterable<_Cell> _cellsIn(
  LocationBounds bounds, {
  bool includeUpperEdge = true,
}) sync* {
  final north = includeUpperEdge
      ? bounds.north.floor().clamp(-90, 89)
      : bounds.north.toInt() - 1;
  for (final range in bounds.splitAtDateLine()) {
    final east = includeUpperEdge
        ? range.east.floor().clamp(-180, 179)
        : range.east.toInt() - 1;
    for (var row = range.south.floor(); row <= north; row++) {
      for (var column = range.west.floor(); column <= east; column++) {
        yield (row: row, column: column);
      }
    }
  }
}

List<LocationBounds> _rectangles(Set<_Cell> missing) {
  final result = <LocationBounds>[];
  while (missing.isNotEmpty) {
    final first = missing.first;
    var east = first.column + 1;
    while (missing.contains((row: first.row, column: east))) {
      east++;
    }
    bool hasRow(int row) {
      for (var column = first.column; column < east; column++) {
        if (!missing.contains((row: row, column: column))) return false;
      }
      return true;
    }

    var north = first.row + 1;
    while (hasRow(north)) {
      north++;
    }
    final region = LocationBounds(
      south: first.row.toDouble(),
      north: north.toDouble(),
      west: first.column.toDouble(),
      east: east.toDouble(),
    );
    missing.removeAll(_cellsIn(region, includeUpperEdge: false));
    result.add(region);
  }
  return result;
}
