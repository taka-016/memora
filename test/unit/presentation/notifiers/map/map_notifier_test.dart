import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memora/application/dtos/group/group_dto.dart';
import 'package:memora/application/dtos/member/member_dto.dart';
import 'package:memora/application/dtos/trip/location_bounds.dart';
import 'package:memora/application/dtos/trip/location_dto.dart';
import 'package:memora/application/dtos/trip/trip_entry_dto.dart';
import 'package:memora/application/usecases/group/get_groups_with_members_usecase.dart';
import 'package:memora/application/usecases/trip/get_locations_in_bounds_usecase.dart';
import 'package:memora/application/usecases/trip/get_trip_summaries_usecase.dart';
import 'package:memora/composition_root/providers/app_providers.dart';
import 'package:memora/composition_root/providers/group_providers.dart';
import 'package:memora/composition_root/providers/trip_providers.dart';
import 'package:memora/core/models/coordinate.dart';
import 'package:memora/core/time/app_clock.dart';
import 'package:memora/presentation/features/trip/trip_entry_mutation_coordinator.dart';
import 'package:memora/presentation/notifiers/map/map_notifier.dart';
import 'package:memora/presentation/notifiers/member/current_member_notifier.dart';
import 'package:memora/presentation/shared/map_views/map_viewport.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../../../../helpers/test_exception.dart';
import 'map_notifier_test.mocks.dart';

class _SignedInMember extends CurrentMemberNotifier {
  _SignedInMember(this.member);

  final MemberDto member;

  @override
  CurrentMemberState build() => CurrentMemberState.loaded(member);

  void signOutAndIn() {
    state = const CurrentMemberState.loading();
    state = CurrentMemberState.loaded(member);
  }
}

class _MapClock implements AppClock {
  var time = DateTime.utc(2026);

  @override
  Future<void> sync() async {}

  @override
  DateTime now() => time;
}

@GenerateMocks([
  GetGroupsWithMembersUsecase,
  GetLocationsInBoundsUsecase,
  GetTripSummariesUsecase,
])
void main() {
  const currentMember = MemberDto(id: 'member', displayName: '太郎');
  const firstGroup = GroupDto(
    id: 'g',
    ownerId: 'member',
    name: '家族',
    members: [],
  );
  const secondGroup = GroupDto(
    id: 'other',
    ownerId: 'member',
    name: '友人',
    members: [],
  );
  const east = LocationBounds(south: 35, north: 35.5, west: 139, east: 139.5);
  const west = LocationBounds(south: 34, north: 34.5, west: 135, east: 135.5);
  const eastCell = LocationBounds(south: 35, north: 36, west: 139, east: 140);
  const westCell = LocationBounds(south: 34, north: 35, west: 135, east: 136);
  const eastCamera = MapCamera(
    target: Coordinate(latitude: 35.2, longitude: 139.2),
    zoom: 12,
  );
  const westCamera = MapCamera(
    target: Coordinate(latitude: 34.2, longitude: 135.2),
    zoom: 10,
  );
  const eastLocation = LocationDto(
    id: 'east',
    tripId: 'trip',
    groupId: 'g',
    latitude: 35.2,
    longitude: 139.2,
  );
  const westLocation = LocationDto(
    id: 'west',
    tripId: 'trip',
    groupId: 'g',
    latitude: 34.2,
    longitude: 135.2,
  );
  const trip = TripEntryDto(id: 'trip', groupId: 'g', year: 2026, name: '旅行');
  final provider = mapNotifierProvider(currentMember);

  late MockGetGroupsWithMembersUsecase groups;
  late MockGetLocationsInBoundsUsecase locations;
  late MockGetTripSummariesUsecase summaries;
  late ProviderContainer container;
  late MapNotifier notifier;
  late ProviderSubscription<MapState> mapSubscription;
  late _SignedInMember signedInMember;
  late _MapClock clock;

  setUp(() async {
    groups = MockGetGroupsWithMembersUsecase();
    locations = MockGetLocationsInBoundsUsecase();
    summaries = MockGetTripSummariesUsecase();
    signedInMember = _SignedInMember(currentMember);
    clock = _MapClock();
    when(groups.execute(currentMember)).thenAnswer((_) async => [firstGroup]);
    when(locations.execute(any, any)).thenAnswer((_) async => []);
    when(summaries.execute(any, any)).thenAnswer((_) async => []);
    container = ProviderContainer(
      overrides: [
        appClockProvider.overrideWithValue(clock),
        currentMemberNotifierProvider.overrideWith(() => signedInMember),
        getGroupsWithMembersUsecaseProvider.overrideWithValue(groups),
        getLocationsInBoundsUsecaseProvider.overrideWithValue(locations),
        getTripSummariesUsecaseProvider.overrideWithValue(summaries),
      ],
    );
    addTearDown(container.dispose);
    mapSubscription = container.listen(provider, (_, _) {});
    notifier = container.read(provider.notifier);
    await notifier.loadGroups();
  });

  test('所属グループが1件なら自動選択し表示範囲が届くまで取得しない', () async {
    expect(container.read(provider).selectedGroup, firstGroup);
    verifyNever(locations.execute(any, any));
    verifyNever(summaries.execute(any, any));
    when(locations.execute('g', eastCell))
        .thenAnswer((_) async => [eastLocation]);
    await notifier.showViewport('g', eastCamera, east);
    expect(container.read(provider).locations, [eastLocation]);
    verifyNever(summaries.execute(any, any));
  });

  test('移動前の取得結果で新しい表示範囲を上書きしない', () async {
    final pending = Completer<List<LocationDto>>();
    when(locations.execute('g', eastCell)).thenAnswer((_) => pending.future);
    when(locations.execute('g', westCell))
        .thenAnswer((_) async => [westLocation]);
    final first = notifier.showViewport('g', eastCamera, east);
    notifier.cameraMoving('g');
    await notifier.showViewport('g', westCamera, west);
    pending.complete([eastLocation]);
    await first;
    expect(container.read(provider).locations, [westLocation]);
  });

  test('グループ切替前の応答を無視し、戻ったグループのカメラ位置を復元する', () async {
    final pending = Completer<List<LocationDto>>();
    when(locations.execute('g', eastCell)).thenAnswer((_) => pending.future);
    final first = notifier.showViewport('g', eastCamera, east);
    notifier.selectGroup(secondGroup);
    await notifier.showViewport('other', westCamera, west);
    pending.complete([eastLocation]);
    await first;
    expect(container.read(provider).locations, isEmpty);
    notifier.selectGroup(firstGroup);
    expect(container.read(provider).initialCamera, eastCamera);
    await notifier.showViewport('g', eastCamera, east);
    expect(container.read(provider).locations, [eastLocation]);
    verify(locations.execute('g', eastCell)).called(1);
  });

  test('地図を閉じた後のログアウトで前回表示位置と区画キャッシュを破棄する', () async {
    when(locations.execute('g', eastCell))
        .thenAnswer((_) async => [eastLocation]);
    await notifier.showViewport('g', eastCamera, east);
    mapSubscription.close();
    await container.pump();

    signedInMember.signOutAndIn();
    container.listen(provider, (_, _) {});
    final reopened = container.read(provider.notifier);
    await reopened.loadGroups();
    expect(container.read(provider).initialCamera, isNull);
    await reopened.showViewport('g', eastCamera, east);
    verify(locations.execute('g', eastCell)).called(2);
  });

  test('表示範囲の取得に失敗した後の再読み込みでも区画を強制再取得する', () async {
    when(locations.execute('g', eastCell))
        .thenAnswer((_) async => [eastLocation]);
    await notifier.showViewport('g', eastCamera, east);
    notifier.visibleRegionFailed('g');
    when(locations.execute('g', eastCell)).thenAnswer((_) async => []);

    await notifier.retryGroupData();
    await notifier.showViewport('g', eastCamera, east);

    expect(container.read(provider).locations, isEmpty);
    verify(locations.execute('g', eastCell)).called(2);
  });

  test('旅行概要の取得失敗後は同じピンで再試行できる', () async {
    when(locations.execute('g', eastCell))
        .thenAnswer((_) async => [eastLocation]);
    when(summaries.execute('g', {'trip'})).thenThrow(TestException('取得失敗'));
    await notifier.showViewport('g', eastCamera, east);
    await notifier.selectPin('g', eastLocation);
    expect(container.read(provider).tripsStatus, MapLoadStatus.error);
    when(summaries.execute('g', {'trip'})).thenAnswer((_) async => [trip]);
    await notifier.retryPinTrips();
    expect(container.read(provider).trips, [trip]);
  });

  test('旅行保存時に地図を動かしても開いているピンの名前と旅行概要が更新される', () async {
    when(locations.execute('g', eastCell))
        .thenAnswer((_) async => [eastLocation]);
    when(summaries.execute('g', {'trip'})).thenAnswer((_) async => [trip]);
    await notifier.showViewport('g', eastCamera, east);
    await notifier.selectPin('g', eastLocation);

    final pending = Completer<List<LocationDto>>();
    final renamed = eastLocation.copyWith(name: '更新後の訪問場所');
    final updated = trip.copyWith(name: '更新後の旅行', locations: [renamed]);
    when(locations.execute('g', eastCell)).thenAnswer((_) => pending.future);
    when(summaries.execute('g', {'trip'})).thenAnswer((_) async => [updated]);
    await container
        .read(tripEntryMutationCoordinatorProvider)
        .refreshAfterMutation(
          tripId: trip.id,
          trip: updated,
          applyTripChange: (_, _, {groupId}) async {},
        );
    notifier.cameraMoving('g');
    final moved = notifier.showViewport('g', eastCamera, east);
    pending.complete([renamed]);
    await moved;

    final state = container.read(provider);
    expect(state.selectedPin?.name, '更新後の訪問場所');
    expect(state.trips.single.name, '更新後の旅行');
  });

  test('区画の有効期限が切れていれば後から取得した旅行概要も更新する', () async {
    when(locations.execute('g', eastCell))
        .thenAnswer((_) async => [eastLocation]);
    when(summaries.execute('g', {'trip'})).thenAnswer((_) async => [trip]);
    await notifier.showViewport('g', eastCamera, east);
    clock.time = clock.time.add(const Duration(minutes: 10));
    await notifier.selectPin('g', eastLocation);
    clock.time = clock.time.add(const Duration(minutes: 6));
    final updated = trip.copyWith(name: '他端末で更新した旅行');
    when(summaries.execute('g', {'trip'})).thenAnswer((_) async => [updated]);

    await notifier.showViewport('g', eastCamera, east);

    expect(container.read(provider).trips, [updated]);
  });

  test('期限切れの旅行概要を再取得中に範囲を表示し直しても問い合わせを重ねない', () async {
    when(locations.execute('g', eastCell))
        .thenAnswer((_) async => [eastLocation]);
    when(summaries.execute('g', {'trip'})).thenAnswer((_) async => [trip]);
    await notifier.showViewport('g', eastCamera, east);
    await notifier.selectPin('g', eastLocation);
    clock.time = clock.time.add(const Duration(minutes: 16));

    final started = Completer<void>();
    final pending = Completer<List<TripEntryDto>>();
    when(summaries.execute('g', {'trip'})).thenAnswer((_) {
      if (!started.isCompleted) started.complete();
      return pending.future;
    });
    final expired = notifier.showViewport('g', eastCamera, east);
    await started.future;
    final visible = Completer<void>();
    final subscription = container.listen(provider, (_, state) {
      if (state.locationsStatus == MapLoadStatus.success &&
          !visible.isCompleted) {
        visible.complete();
      }
    });
    addTearDown(subscription.close);
    final repeated = notifier.showViewport('g', eastCamera, east);
    await visible.future;
    final updated = trip.copyWith(name: '他端末で更新した旅行');
    pending.complete([updated]);
    await Future.wait([expired, repeated]);

    expect(container.read(provider).trips, [updated]);
    verify(summaries.execute('g', {'trip'})).called(2);
  });

  test('旅行削除の通知で表示範囲の訪問場所を再取得しピンを閉じる', () async {
    when(locations.execute('g', eastCell))
        .thenAnswer((_) async => [eastLocation]);
    when(summaries.execute('g', {'trip'})).thenAnswer((_) async => [trip]);
    await notifier.showViewport('g', eastCamera, east);
    await notifier.selectPin('g', eastLocation);
    when(locations.execute('g', eastCell)).thenAnswer((_) async => []);
    final refreshed = Completer<void>();
    final subscription = container.listen(provider, (_, state) {
      if (state.locationsStatus == MapLoadStatus.success &&
          state.locations.isEmpty &&
          !refreshed.isCompleted) {
        refreshed.complete();
      }
    });
    addTearDown(subscription.close);
    await container
        .read(tripEntryMutationCoordinatorProvider)
        .refreshAfterMutation(
          tripId: 'trip',
          groupId: 'g',
          applyTripChange: (_, _, {groupId}) async {},
        );
    await refreshed.future;
    expect(container.read(provider).locations, isEmpty);
    expect(container.read(provider).trips, isEmpty);
    verify(locations.execute('g', eastCell)).called(2);
  });
}
