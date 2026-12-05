import 'package:flutter_test/flutter_test.dart';
import 'package:memora/application/dtos/trip/location_bounds.dart';
import 'package:memora/application/dtos/trip/location_dto.dart';
import 'package:memora/application/usecases/trip/map_location_cache.dart';

import '../../../../helpers/test_exception.dart';

void main() {
  const first = LocationBounds(
    south: 35.1,
    north: 35.4,
    west: 139.1,
    east: 139.4,
  );
  const next = LocationBounds(
    south: 35.2,
    north: 35.5,
    west: 139.5,
    east: 139.8,
  );
  const wide = LocationBounds(
    south: 35.2,
    north: 35.5,
    west: 139.5,
    east: 141.8,
  );
  const location = LocationDto(
    id: 'l',
    groupId: 'g',
    tripId: 't',
    latitude: 35.3,
    longitude: 139.3,
  );
  late DateTime now;
  late List<LocationBounds> requests;
  late MapLocationCache cache;
  late bool fail;

  setUp(() {
    now = DateTime.utc(2026);
    requests = [];
    fail = false;
    cache = MapLocationCache(
      now: () => now,
      fetch: (_, bounds) async {
        requests.add(bounds);
        if (fail) throw TestException('通信断');
        return bounds.west == 139 ? [location] : [];
      },
    );
  });

  test('同じ区画でも実際の表示範囲内の訪問場所だけを返す', () async {
    expect(await cache.load('g', first), [location]);
    expect(await cache.load('g', next), isEmpty);
    expect(await cache.load('g', first), [location]);
    expect(requests, [
      const LocationBounds(south: 35, north: 36, west: 139, east: 140),
    ]);
  });

  test('ズームアウトでは隣接する未取得区画をまとめて取得し空の区画も再利用する', () async {
    await cache.load('g', first);
    expect(await cache.load('g', wide), isEmpty);
    expect(await cache.load('g', wide), isEmpty);
    expect(
      requests.last,
      const LocationBounds(south: 35, north: 36, west: 140, east: 142),
    );
    expect(requests, hasLength(2));
  });

  test('通信断から再試行でき、期限切れと手動再読み込みで再取得する', () async {
    fail = true;
    await expectLater(cache.load('g', first), throwsA(isA<TestException>()));
    fail = false;
    await cache.load('g', first);
    await cache.load('g', first);
    expect(requests, hasLength(2));
    await cache.load('g', first, force: true);
    now = now.add(const Duration(minutes: 16));
    await cache.load('g', first);
    expect(requests, hasLength(4));
  });

  test('旅行の変更時は変更前後の区画を無効化し別グループには影響しない', () async {
    await cache.load('g', wide);
    await cache.load('other', first);
    final change = cache.invalidateTrip('g', 't', [
      location.copyWith(longitude: 141.3),
    ]);
    expect(change.overlaps('g', first), isTrue);
    expect(change.overlaps('other', first), isFalse);
    expect(await cache.load('g', wide), isEmpty);
    expect(
      requests.skip(2).map((bounds) => bounds.west),
      unorderedEquals([139.0, 141.0]),
    );
    await cache.load('other', first);
    expect(requests, hasLength(4));
  });
}
