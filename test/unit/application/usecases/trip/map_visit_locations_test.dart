import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:memora/application/dtos/trip/location_dto.dart';
import 'package:memora/application/usecases/trip/map_visit_locations.dart';
import 'package:memora/core/models/geographic_bounds.dart';

const _tokyo = LocationDto(
  id: 'tokyo',
  tripId: 'trip',
  groupId: 'group',
  latitude: 35.68,
  longitude: 139.76,
);
const _nearTokyo = GeographicBounds(
  south: 35.6,
  north: 35.7,
  west: 139.7,
  east: 139.8,
);
const _outsideTokyo = GeographicBounds(
  south: 35.1,
  north: 35.2,
  west: 139.1,
  east: 139.2,
);

void main() {
  test('広域の未取得区画をまとめ、日付変更線の両側と空の区画を再利用する', () async {
    final queries = <GeographicBounds>[];
    final visits = MapVisitLocations(
      now: () => DateTime.utc(2026),
      fetch: (_, bounds) async {
        queries.add(bounds);
        return (locations: const <LocationDto>[], isComplete: true);
      },
    );
    const area = GeographicBounds(
      south: -0.5,
      north: 1.5,
      west: 178.5,
      east: -178.5,
    );

    expect((await visits.load('group', area)).isComplete, isTrue);
    expect(queries, const [
      GeographicBounds(south: -1, north: 2, west: 178, east: 180),
      GeographicBounds(south: -1, north: 2, west: -180, east: -178),
    ]);
    await visits.load('group', area);
    expect(queries, hasLength(2));
  });

  test('通信断の結果は再試行し、取得済み区画を実際の表示範囲で絞り込む', () async {
    var calls = 0;
    final now = DateTime.utc(2026);
    final visits = MapVisitLocations(
      now: () => now,
      fetch: (_, _) async =>
          (locations: const [_tokyo], isComplete: ++calls > 1),
    );

    final incomplete = await visits.load('group', _nearTokyo);
    expect(incomplete.locations, [_tokyo]);
    expect(incomplete.isComplete, isFalse);
    expect((await visits.load('group', _nearTokyo)).isComplete, isTrue);
    expect((await visits.load('group', _outsideTokyo)).locations, isEmpty);
    expect(calls, 2);
  });

  test('地図を開いている間は15分を過ぎても取得済みの区画を再利用する', () async {
    var now = DateTime.utc(2026);
    var calls = 0;
    final visits = MapVisitLocations(
      now: () => now,
      fetch: (_, _) async {
        calls++;
        return (locations: const [_tokyo], isComplete: true);
      },
    );

    await visits.load('group', _nearTokyo);
    now = now.add(const Duration(hours: 1));

    expect((await visits.load('group', _nearTokyo)).locations, [_tokyo]);
    expect(calls, 1);
  });

  test('再読み込み時に通信が途切れても訪問場所を残し、次の取得で反映する', () async {
    var calls = 0;
    final visits = MapVisitLocations(
      now: () => DateTime.utc(2026),
      fetch: (_, _) async => (
        locations: ++calls == 1 ? const [_tokyo] : const <LocationDto>[],
        isComplete: calls != 2,
      ),
    );

    await visits.load('group', _nearTokyo);
    final unavailable = await visits.load('group', _nearTokyo, refresh: true);
    expect(unavailable.locations, [_tokyo]);
    expect(unavailable.isComplete, isFalse);

    final refreshed = await visits.load('group', _nearTokyo);
    expect(refreshed.locations, isEmpty);
    expect(refreshed.isComplete, isTrue);
  });

  test('削除前に始めた問い合わせの訪問場所を再利用しない', () async {
    final pending =
        Completer<({List<LocationDto> locations, bool isComplete})>();
    var calls = 0;
    final visits = MapVisitLocations(
      now: () => DateTime.utc(2026),
      fetch: (_, _) async {
        if (++calls == 1) return pending.future;
        return (locations: const <LocationDto>[], isComplete: true);
      },
    );

    final loading = visits.load('group', _nearTokyo);
    visits.invalidateTrip('group', 'trip', const []);
    pending.complete((locations: [_tokyo], isComplete: true));

    expect((await loading).locations, isEmpty);
    expect(calls, 2);
  });

  test('旅行の削除後、移動前の表示範囲を再取得しない', () async {
    final pending =
        Completer<({List<LocationDto> locations, bool isComplete})>();
    var calls = 0;
    var isVisible = true;
    final visits = MapVisitLocations(
      now: () => DateTime.utc(2026),
      fetch: (_, _) async {
        if (++calls == 1) return pending.future;
        return (locations: const <LocationDto>[], isComplete: true);
      },
    );

    final loading = visits.load('group', _nearTokyo, canRetry: () => isVisible);
    isVisible = false;
    visits.invalidateTrip('group', 'trip', const []);
    pending.complete((locations: [_tokyo], isComplete: true));
    await loading;

    expect(calls, 1);
    expect((await visits.load('group', _nearTokyo)).locations, isEmpty);
    expect(calls, 2);
  });

  test('旅行保存後は変更前後の区画だけを再取得する', () async {
    final queries = <GeographicBounds>[];
    final visits = MapVisitLocations(
      now: () => DateTime.utc(2026),
      fetch: (_, area) async {
        queries.add(area);
        return (
          locations:
              area.west <= _tokyo.longitude && area.east > _tokyo.longitude
              ? const [_tokyo]
              : const <LocationDto>[],
          isComplete: true,
        );
      },
    );
    const area = GeographicBounds(
      south: 35.5,
      north: 35.8,
      west: 138.5,
      east: 141.5,
    );
    await visits.load('group', area);
    queries.clear();

    final affected = visits.invalidateTrip('group', 'trip', [
      _tokyo.copyWith(longitude: 141.5).coordinate,
    ]);
    expect(affected(area), isTrue);
    expect(
      affected(
        const GeographicBounds(
          south: 35.5,
          north: 35.8,
          west: 140.1,
          east: 140.9,
        ),
      ),
      isFalse,
    );
    await visits.load('group', area);
    expect(queries.map((query) => query.west), [139, 141]);
  });
}
