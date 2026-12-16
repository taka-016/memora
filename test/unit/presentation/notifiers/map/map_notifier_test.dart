import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memora/application/dtos/group/group_dto.dart';
import 'package:memora/application/dtos/member/member_dto.dart';
import 'package:memora/application/dtos/trip/location_dto.dart';
import 'package:memora/application/models/startup_common_data.dart';
import 'package:memora/composition_root/providers/startup_common_data_providers.dart';
import 'package:memora/presentation/notifiers/startup/startup_common_data_notifier.dart';
import 'package:memora/application/queries/trip/location_query_service.dart';
import 'package:memora/application/usecases/group/get_groups_with_members_usecase.dart';
import 'package:memora/application/usecases/location/get_current_location_usecase.dart';
import 'package:memora/application/usecases/trip/get_locations_in_area_usecase.dart';
import 'package:memora/composition_root/factories/query_service_factory.dart';
import 'package:memora/composition_root/providers/group_providers.dart';
import 'package:memora/composition_root/providers/location_providers.dart';
import 'package:memora/composition_root/providers/trip_providers.dart';
import 'package:memora/core/models/coordinate.dart';
import 'package:memora/core/models/geographic_bounds.dart';
import 'package:memora/presentation/notifiers/map/map_notifier.dart';
import 'package:memora/presentation/notifiers/member/current_member_notifier.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../../../../helpers/fake_current_member_notifier.dart';
import 'map_notifier_test.mocks.dart';

@GenerateMocks([GetGroupsWithMembersUsecase, GetCurrentLocationUsecase])
void main() {
  const currentMember = MemberDto(id: 'member-1', displayName: '太郎');
  const firstGroup = GroupDto(
    id: 'group-1',
    ownerId: 'member-1',
    name: '家族',
    members: [],
  );
  const secondGroup = GroupDto(
    id: 'group-2',
    ownerId: 'member-1',
    name: '友人',
    members: [],
  );
  const location = LocationDto(
    id: 'location-1',
    tripId: 'trip-1',
    groupId: 'group-1',
    latitude: 35.5,
    longitude: 139.5,
  );
  const viewport = GeographicBounds(
    south: 35.1,
    north: 35.9,
    west: 139.1,
    east: 139.9,
  );
  const position = (
    target: Coordinate(latitude: 35.5, longitude: 139.5),
    zoom: 12.0,
    bearing: 23.0,
    tilt: 4.0,
  );
  final provider = mapNotifierProvider(currentMember);
  late ProviderContainer container;
  late MockGetGroupsWithMembersUsecase groups;
  late MockGetCurrentLocationUsecase currentLocation;
  late _LocationQuery locations;

  setUp(() {
    groups = MockGetGroupsWithMembersUsecase();
    currentLocation = MockGetCurrentLocationUsecase();
    locations = _LocationQuery();
    when(groups.execute(currentMember)).thenAnswer((_) async => [firstGroup]);
    when(currentLocation.executeIfPermitted()).thenAnswer((_) async => null);
    container = ProviderContainer(
      overrides: [
        startupCommonDataOwnerProvider.overrideWithValue('account'),
        startupCommonDataNotifierProvider.overrideWith(
          () => _CommonGroups(firstGroup),
        ),
        currentMemberNotifierProvider.overrideWith(
          () => FakeCurrentMemberNotifier.loaded(currentMember),
        ),
        getGroupsWithMembersUsecaseProvider.overrideWithValue(groups),
        getCurrentLocationUsecaseProvider.overrideWithValue(currentLocation),
        locationQueryServiceProvider.overrideWithValue(locations),
        getLocationsInAreaUsecaseProvider.overrideWithValue(
          GetLocationsInAreaUsecase(locations),
        ),
      ],
    );
    addTearDown(container.dispose);
  });

  Future<MapNotifier> start() async {
    container.listen(provider, (_, _) {});
    final notifier = container.read(provider.notifier);
    await notifier.loadGroups();
    return notifier;
  }

  test('地図は共通の所属一覧を使い解除されたグループを一覧と選択から外す', () async {
    final common = container.read(
      startupCommonDataNotifierProvider.notifier,
    ) as _CommonGroups;
    await start();
    expect(container.read(provider).selectedGroup, firstGroup);
    common.replace([firstGroup, secondGroup]);
    expect(container.read(provider).selectedGroup, firstGroup);
    expect(container.read(provider).groups, [firstGroup, secondGroup]);
    common.replace([secondGroup]);
    expect(container.read(provider).groups, [secondGroup]);
    expect(container.read(provider).selectedGroup, secondGroup);
    verifyNever(groups.execute(currentMember));
  });

  test('所属グループが1件なら自動選択し地図の表示範囲が決まってから訪問場所を取得する', () async {
    final notifier = await start();
    expect(container.read(provider).selectedGroup, firstGroup);
    expect(locations.requests, isEmpty);

    await notifier.showViewport(firstGroup.id, viewport, position);
    expect(locations.requests, [firstGroup.id]);
  });

  test('選択したグループの最新の旅行の訪問場所を初期位置に使う', () async {
    locations.latest = location;
    when(
      currentLocation.executeIfPermitted(),
    ).thenAnswer((_) async => const Coordinate(latitude: 35, longitude: 139));

    await start();

    expect(locations.latestRequests, [firstGroup.id]);
    expect(
      container.read(provider).initialPosition?.target,
      location.coordinate,
    );
    verifyNever(currentLocation.executeIfPermitted());
    expect(locations.requests, isEmpty);
  });

  test('グループ切替で古い応答を破棄し、戻ると前回のカメラ位置を復元する', () async {
    final pending = Completer<MapVisitLocationsResult>();
    locations.fetch = (groupId) async {
      if (groupId == firstGroup.id) return pending.future;
      return (locations: const <LocationDto>[], isComplete: true);
    };
    final notifier = await start();
    final first = notifier.showViewport(firstGroup.id, viewport, position);
    await notifier.selectGroup(secondGroup);
    await notifier.showViewport(secondGroup.id, viewport, position);
    pending.complete((locations: [location], isComplete: true));
    await first;

    expect(container.read(provider).selectedGroup, secondGroup);
    expect(container.read(provider).locations, isEmpty);
    await notifier.selectGroup(firstGroup);
    expect(container.read(provider).initialPosition, position);
    await notifier.showViewport(firstGroup.id, viewport, position);
    expect(container.read(provider).locations, [location]);
    expect(locations.requests, [firstGroup.id, secondGroup.id]);
  });

  test('表示範囲の取得に失敗して再読み込みすると取得済みの訪問場所も取り直す', () async {
    final notifier = await start();
    await notifier.showViewport(firstGroup.id, viewport, position);
    notifier.cameraMoveStarted(firstGroup.id);
    notifier.viewportReadFailed(firstGroup.id);
    locations.fetch = (_) async => (locations: [location], isComplete: true);

    await notifier.reloadLocations();
    await notifier.showViewport(firstGroup.id, viewport, position);

    expect(container.read(provider).locations, [location]);
    expect(locations.requests, [firstGroup.id, firstGroup.id]);
  });

  test('移動開始前の応答は次の表示範囲の訪問場所を上書きしない', () async {
    final pending = Completer<MapVisitLocationsResult>();
    locations.fetch = (_) => pending.future;
    final notifier = await start();
    final first = notifier.showViewport(firstGroup.id, viewport, position);
    notifier.cameraMoveStarted(firstGroup.id);
    pending.complete((locations: [location], isComplete: true));
    await first;

    expect(container.read(provider).locations, isEmpty);
    expect(container.read(provider).locationsStatus, MapLoadStatus.initial);
  });
}

class _LocationQuery implements LocationQueryService {
  final requests = <String>[];
  final latestRequests = <String>[];
  LocationDto? latest;

  @override
  Future<LocationDto?> getLatestTripLocation(String groupId) async {
    latestRequests.add(groupId);
    return latest;
  }

  Future<MapVisitLocationsResult> Function(String) fetch = (_) async =>
      (locations: const <LocationDto>[], isComplete: true);

  @override
  Future<MapVisitLocationsResult> getLocationsInArea(
    String groupId,
    GeographicBounds area,
  ) {
    requests.add(groupId);
    return fetch(groupId);
  }
}

class _CommonGroups extends StartupCommonDataNotifier {
  _CommonGroups(this.initial);
  final GroupDto initial;
  @override
  StartupCommonDataState build() =>
      StartupCommonDataState(data: StartupCommonData(groups: [initial]));
  void replace(List<GroupDto> groups) {
    state = StartupCommonDataState(data: StartupCommonData(groups: groups));
  }
}
