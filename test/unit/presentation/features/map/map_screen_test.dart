import 'package:memora/composition_root/providers/calendar_itinerary_providers.dart';
import 'package:memora/presentation/shared/map_views/google_map_view_builder.dart';
import 'package:memora/presentation/shared/map_views/placeholder_map_view_builder.dart';
import 'package:memora/composition_root/providers/group_providers.dart';
import 'package:memora/composition_root/providers/location_providers.dart';
import 'package:memora/composition_root/providers/trip_providers.dart';

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:memora/application/dtos/group/group_dto.dart';
import 'package:memora/application/dtos/member/member_dto.dart';
import 'package:memora/application/dtos/trip/location_dto.dart';
import 'package:memora/application/dtos/trip/trip_entry_dto.dart';
import 'package:memora/application/usecases/group/get_groups_with_members_usecase.dart';
import 'package:memora/application/usecases/trip/get_locations_in_bounds_usecase.dart';
import 'package:memora/application/usecases/trip/get_trip_summaries_usecase.dart';
import 'package:memora/application/usecases/trip/get_trip_entry_by_id_usecase.dart';
import 'package:memora/application/usecases/trip/update_trip_entry_usecase.dart';
import 'package:memora/presentation/features/map/map_pin_bottom_sheet.dart';
import 'package:memora/presentation/features/map/map_screen.dart';
import 'package:memora/presentation/features/trip/trip_edit_modal.dart';
import 'package:memora/presentation/notifiers/member/current_member_notifier.dart';
import 'package:memora/presentation/shared/map_views/placeholder_map_view.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../../../../helpers/fake_current_member_notifier.dart';
import '../../../../helpers/test_exception.dart';
import '../../shared/map_views/location_map_view_test.mocks.dart'
    show MockGetCurrentLocationUsecase, MockGoogleMapController;
import 'map_screen_test.mocks.dart';

@GenerateMocks([
  GetGroupsWithMembersUsecase,
  GetLocationsInBoundsUsecase,
  GetTripSummariesUsecase,
  GetTripEntryByIdUsecase,
  UpdateTripEntryUsecase,
])
void main() {
  const testMember = MemberDto(id: 'test-member-id', displayName: 'テストメンバー');
  const testGroup = GroupDto(
    id: 'group1',
    ownerId: 'owner',
    name: '家族',
    members: [],
  );

  group('MapScreen', () {
    late MockGetGroupsWithMembersUsecase mockGetGroupsWithMembersUsecase;
    late MockGetLocationsInBoundsUsecase mockGetLocationsInBoundsUsecase;
    late MockGetTripSummariesUsecase mockGetTripSummariesUsecase;
    late MockGetTripEntryByIdUsecase mockGetTripEntryByIdUsecase;
    late MockUpdateTripEntryUsecase mockUpdateTripEntryUsecase;

    setUp(() {
      mockGetGroupsWithMembersUsecase = MockGetGroupsWithMembersUsecase();
      mockGetLocationsInBoundsUsecase = MockGetLocationsInBoundsUsecase();
      mockGetTripSummariesUsecase = MockGetTripSummariesUsecase();
      mockGetTripEntryByIdUsecase = MockGetTripEntryByIdUsecase();
      mockUpdateTripEntryUsecase = MockUpdateTripEntryUsecase();
      when(mockGetGroupsWithMembersUsecase.execute(testMember))
          .thenAnswer((_) async => const [testGroup]);
      when(mockGetLocationsInBoundsUsecase.execute(any, any))
          .thenAnswer((_) async => const []);
      when(mockGetTripSummariesUsecase.execute(any, any))
          .thenAnswer((_) async => const []);
      when(mockGetTripEntryByIdUsecase.execute(any))
          .thenAnswer((_) async => null);
    });

    Widget buildTestWidget({bool isTestEnvironment = true}) {
      final currentLocation = MockGetCurrentLocationUsecase();
      when(currentLocation.execute(interactive: false))
          .thenAnswer((_) async => null);
      return ProviderScope(
        overrides: [
          getCurrentLocationUsecaseProvider.overrideWithValue(currentLocation),
          captureCalendarTripChangeProvider.overrideWithValue(
            () => (_, _, {groupId}) async {},
          ),
          getGroupsWithMembersUsecaseProvider.overrideWithValue(
            mockGetGroupsWithMembersUsecase,
          ),
          getLocationsInBoundsUsecaseProvider.overrideWithValue(
            mockGetLocationsInBoundsUsecase,
          ),
          getTripSummariesUsecaseProvider.overrideWithValue(
            mockGetTripSummariesUsecase,
          ),
          getTripEntryByIdUsecaseProvider.overrideWithValue(
            mockGetTripEntryByIdUsecase,
          ),
          updateTripEntryUsecaseProvider.overrideWithValue(
            mockUpdateTripEntryUsecase,
          ),
          currentMemberNotifierProvider.overrideWith(
            () => FakeCurrentMemberNotifier.loaded(testMember),
          ),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: MapScreen(
              mapViewBuilder: isTestEnvironment
                  ? const PlaceholderMapViewBuilder()
                  : const GoogleMapViewBuilder(),
            ),
          ),
        ),
      );
    }

    Future<void> showViewport(
      WidgetTester tester, {
      CameraPosition? position,
      MockGoogleMapController? mapController,
    }) async {
      final map = tester.widget<GoogleMap>(find.byType(GoogleMap));
      final controller = mapController ?? MockGoogleMapController();
      when(controller.getVisibleRegion()).thenAnswer(
        (_) async => LatLngBounds(
          southwest: const LatLng(20, 125),
          northeast: const LatLng(40, 145),
        ),
      );
      map.onMapCreated!(controller);
      if (position != null) {
        map.onCameraMoveStarted!();
        map.onCameraMove!(position);
        map.onCameraIdle!();
      }
      await tester.pumpAndSettle();
    }

    testWidgets('所属グループが1件の場合は選択を省略して地図とグループ名を表示する', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.byType(PlaceholderMapView), findsOneWidget);
      expect(find.byKey(const Key('map_group_selector')), findsOneWidget);
      expect(find.text('家族'), findsOneWidget);
    });

    testWidgets('地図上に再読み込みアイコンを常時表示する', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      final reloadButton = find.byKey(const Key('map_reload_button'));
      expect(reloadButton, findsOneWidget);
      expect(
        find.descendant(of: reloadButton, matching: find.byIcon(Icons.refresh)),
        findsOneWidget,
      );
    });

    testWidgets('地図は上端に余白を追加せずAndroidのナビゲーション領域を避けて表示する', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(800, 600);
      tester.view.padding = const FakeViewPadding(top: 24, bottom: 48);
      tester.view.viewPadding = const FakeViewPadding(top: 24, bottom: 48);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.view.resetViewPadding);

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      final mapRect = tester.getRect(find.byKey(const Key('map_view')));
      final scaffoldRect = tester.getRect(find.byType(Scaffold));

      expect(mapRect.top, scaffoldRect.top);
      expect(
        mapRect.bottom,
        scaffoldRect.bottom - tester.view.viewPadding.bottom,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('所属グループが2件以上の場合は選択後に対象グループの地図を表示する', (tester) async {
      const groups = [
        GroupDto(id: 'group1', ownerId: 'owner', name: '家族', members: []),
        GroupDto(id: 'group2', ownerId: 'owner', name: '友人', members: []),
      ];
      const locations = [
        LocationDto(
          id: 'location1',
          tripId: 'trip1',
          groupId: 'group2',
          latitude: 35.6812,
          longitude: 139.7671,
          name: '東京駅',
        ),
      ];

      when(mockGetGroupsWithMembersUsecase.execute(testMember))
          .thenAnswer((_) async => groups);
      when(mockGetLocationsInBoundsUsecase.execute('group2', any))
          .thenAnswer((_) async => locations);

      await tester.pumpWidget(buildTestWidget(isTestEnvironment: false));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('map_group_list')), findsOneWidget);
      expect(find.byKey(const Key('map_view')), findsNothing);

      await tester.tap(find.text('友人'));
      await tester.pumpAndSettle();
      await showViewport(tester);

      expect(find.byKey(const Key('map_view')), findsOneWidget);
      expect(find.byKey(const Key('map_group_list')), findsNothing);
      expect(find.text('友人'), findsOneWidget);
      verify(mockGetGroupsWithMembersUsecase.execute(testMember)).called(1);
      verify(mockGetLocationsInBoundsUsecase.execute('group2', any)).called(1);
      verifyNever(mockGetTripSummariesUsecase.execute('group2', any));
      verifyNever(mockGetLocationsInBoundsUsecase.execute('group1', any));
      verifyNever(mockGetTripSummariesUsecase.execute('group1', any));
    });

    testWidgets('訪問場所を取得しても既定の地図位置を動かさない', (tester) async {
      const groups = [
        GroupDto(id: 'group1', ownerId: 'owner', name: '家族', members: []),
      ];
      const locations = [
        LocationDto(
          id: 'location1',
          tripId: 'trip1',
          groupId: 'group1',
          latitude: 34.6937,
          longitude: 135.5023,
          name: '大阪駅',
        ),
        LocationDto(
          id: 'location2',
          tripId: 'trip1',
          groupId: 'group1',
          latitude: 26.217,
          longitude: 127.719,
          name: '首里城',
        ),
      ];

      when(mockGetGroupsWithMembersUsecase.execute(testMember))
          .thenAnswer((_) async => groups);
      when(mockGetLocationsInBoundsUsecase.execute('group1', any))
          .thenAnswer((_) async => locations);

      await tester.pumpWidget(buildTestWidget(isTestEnvironment: false));
      await tester.pumpAndSettle();

      final googleMap = tester.widget<GoogleMap>(find.byType(GoogleMap));
      final initialPosition = googleMap.initialCameraPosition;

      expect(initialPosition.target.latitude, 35.681236);
      expect(initialPosition.target.longitude, 139.767125);
      verifyNever(mockGetTripSummariesUsecase.execute(any, any));
      const previousPosition = CameraPosition(
        target: LatLng(34.2, 135.4),
        zoom: 11,
      );
      await showViewport(tester, position: previousPosition);
      expect(
        tester.widget<GoogleMap>(find.byType(GoogleMap)).markers,
        hasLength(2),
      );
      expect(find.byType(MapPinBottomSheet), findsNothing);

      expect(find.text('大阪駅'), findsNothing);
      expect(find.text('首里城'), findsNothing);
    });

    testWidgets('同一座標のlocationsはピンと左右移動の対象を1件にまとめる', (tester) async {
      const groups = [
        GroupDto(id: 'group1', ownerId: 'owner', name: '家族', members: []),
      ];
      const locations = [
        LocationDto(
          id: 'location1',
          tripId: 'trip1',
          groupId: 'group1',
          latitude: 34.6937,
          longitude: 135.5023,
          name: '大阪駅',
        ),
        LocationDto(
          id: 'location2',
          tripId: 'trip2',
          groupId: 'group1',
          latitude: 34.6937,
          longitude: 135.5023,
          name: '大阪駅2回目',
        ),
        LocationDto(
          id: 'location3',
          tripId: 'trip3',
          groupId: 'group1',
          latitude: 26.217,
          longitude: 127.719,
          name: '首里城',
        ),
      ];

      when(mockGetGroupsWithMembersUsecase.execute(testMember))
          .thenAnswer((_) async => groups);
      when(mockGetLocationsInBoundsUsecase.execute('group1', any))
          .thenAnswer((_) async => locations);

      await tester.pumpWidget(buildTestWidget(isTestEnvironment: false));
      await tester.pumpAndSettle();

      await showViewport(tester);
      final googleMap = tester.widget<GoogleMap>(find.byType(GoogleMap));

      expect(googleMap.markers, hasLength(2));
      expect(
        googleMap.markers.map((marker) => marker.markerId.value),
        containsAll(['location1', 'location3']),
      );
      expect(
        googleMap.markers.map((marker) => marker.markerId.value),
        isNot(contains('location2')),
      );

      final firstMarker = googleMap.markers.singleWhere(
        (marker) => marker.markerId.value == 'location1',
      );
      firstMarker.onTap?.call();
      await tester.pumpAndSettle();

      expect(find.text('大阪駅'), findsOneWidget);

      await tester.tap(find.byKey(const Key('location_detail_next_button')));
      await tester.pumpAndSettle();

      expect(find.text('大阪駅2回目'), findsNothing);
      expect(find.text('首里城'), findsOneWidget);
    });

    testWidgets('回転した地図で次のピンを開くときは画面外の訪問場所を飛ばす', (tester) async {
      const first = LocationDto(
        id: 'visible-1',
        tripId: 'trip1',
        groupId: 'group1',
        latitude: 26.21,
        longitude: 127.71,
        name: '最初の訪問場所',
      );
      final outside = first.copyWith(
        id: 'outside',
        latitude: 26.22,
        longitude: 127.72,
        name: '画面外の訪問場所',
      );
      final last = first.copyWith(
        id: 'visible-2',
        latitude: 26.23,
        longitude: 127.73,
        name: '次の訪問場所',
      );
      when(mockGetLocationsInBoundsUsecase.execute('group1', any))
          .thenAnswer((_) async => [first, outside, last]);
      final controller = MockGoogleMapController();
      when(controller.getScreenCoordinate(const LatLng(26.21, 127.71)))
          .thenAnswer((_) async => const ScreenCoordinate(x: 100, y: 180));
      when(controller.getScreenCoordinate(const LatLng(26.22, 127.72)))
          .thenAnswer((_) async => const ScreenCoordinate(x: -10, y: 180));
      when(controller.getScreenCoordinate(const LatLng(26.23, 127.73)))
          .thenAnswer((_) async => const ScreenCoordinate(x: 120, y: 180));
      await tester.pumpWidget(buildTestWidget(isTestEnvironment: false));
      await tester.pumpAndSettle();
      await showViewport(
        tester,
        mapController: controller,
        position: const CameraPosition(
          target: LatLng(26.22, 127.72),
          bearing: 45,
        ),
      );
      final map = tester.widget<GoogleMap>(find.byType(GoogleMap));
      map.markers
          .singleWhere((item) => item.markerId.value == first.id)
          .onTap
          ?.call();
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('location_detail_next_button')));
      await tester.pumpAndSettle();
      expect(find.text('次の訪問場所'), findsOneWidget);
      expect(find.text('画面外の訪問場所'), findsNothing);
    });

    testWidgets('回転した地図で訪問場所が画面外にしかなければ空の案内を表示する', (tester) async {
      const outside = LocationDto(
        id: 'outside',
        tripId: 'trip1',
        groupId: 'group1',
        latitude: 26.22,
        longitude: 127.72,
      );
      when(mockGetLocationsInBoundsUsecase.execute('group1', any))
          .thenAnswer((_) async => [outside]);
      final controller = MockGoogleMapController();
      when(controller.getScreenCoordinate(const LatLng(26.22, 127.72)))
          .thenAnswer((_) async => const ScreenCoordinate(x: -10, y: 180));
      await tester.pumpWidget(buildTestWidget(isTestEnvironment: false));
      await tester.pumpAndSettle();
      await showViewport(
        tester,
        mapController: controller,
        position: const CameraPosition(
          target: LatLng(26.3, 127.7),
          bearing: 45,
        ),
      );

      expect(find.text('この表示範囲には訪問場所がありません'), findsOneWidget);
      expect(tester.widget<GoogleMap>(find.byType(GoogleMap)).markers, isEmpty);
    });

    testWidgets('カメラを動かさずに地図を広げても新しく見える訪問場所を取得する', (tester) async {
      await tester.binding.setSurfaceSize(const Size(500, 700));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      const location = LocationDto(
        id: 'outside-before-resize',
        tripId: 'trip1',
        groupId: 'group1',
        latitude: 35.6,
        longitude: 140.6,
      );
      when(mockGetLocationsInBoundsUsecase.execute('group1', any))
          .thenAnswer((_) async => [location]);
      final controller = MockGoogleMapController();
      when(controller.getVisibleRegion()).thenAnswer(
        (_) async => LatLngBounds(
          southwest: const LatLng(35.5, 139.5),
          northeast: const LatLng(35.8, 139.8),
        ),
      );
      await tester.pumpWidget(buildTestWidget(isTestEnvironment: false));
      await tester.pumpAndSettle();
      tester.widget<GoogleMap>(find.byType(GoogleMap)).onMapCreated!(
        controller,
      );
      await tester.pumpAndSettle();
      expect(tester.widget<GoogleMap>(find.byType(GoogleMap)).markers, isEmpty);

      when(controller.getVisibleRegion()).thenAnswer(
        (_) async => LatLngBounds(
          southwest: const LatLng(35.5, 139.5),
          northeast: const LatLng(35.8, 140.8),
        ),
      );
      await tester.binding.setSurfaceSize(const Size(900, 700));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<GoogleMap>(find.byType(GoogleMap))
            .markers
            .single
            .markerId
            .value,
        location.id,
      );
    });

    testWidgets('選択したピンと同一座標のlocationsに紐づく旅行だけを一覧表示する', (tester) async {
      const group = GroupDto(
        id: 'group1',
        ownerId: 'owner',
        name: '家族',
        members: [],
      );
      const locations = [
        LocationDto(
          id: 'location1',
          tripId: 'trip1',
          groupId: 'group1',
          latitude: 26.217,
          longitude: 127.719,
          name: '首里城',
        ),
        LocationDto(
          id: 'location2',
          tripId: 'trip2',
          groupId: 'group1',
          latitude: 26.217,
          longitude: 127.719,
          name: '首里城2回目',
        ),
        LocationDto(
          id: 'location3',
          tripId: 'trip3',
          groupId: 'group1',
          latitude: 35.6812,
          longitude: 139.7671,
          name: '東京駅',
        ),
      ];
      final trips = [
        TripEntryDto(
          id: 'trip1',
          groupId: 'group1',
          year: 2023,
          name: '沖縄旅行2023',
          startDate: DateTime(2023, 4),
        ),
        TripEntryDto(
          id: 'trip2',
          groupId: 'group1',
          year: 2024,
          name: '沖縄旅行2024',
          startDate: DateTime(2024, 5),
        ),
        TripEntryDto(
          id: 'trip3',
          groupId: 'group1',
          year: 2024,
          name: '東京旅行',
          startDate: DateTime(2024, 6),
        ),
      ];
      when(mockGetGroupsWithMembersUsecase.execute(testMember))
          .thenAnswer((_) async => const [group]);
      when(mockGetLocationsInBoundsUsecase.execute('group1', any))
          .thenAnswer((_) async => locations);
      when(mockGetTripSummariesUsecase.execute('group1', any))
          .thenAnswer((_) async => trips);

      await tester.pumpWidget(buildTestWidget(isTestEnvironment: false));
      await tester.pumpAndSettle();

      await showViewport(tester);
      verifyNever(mockGetTripSummariesUsecase.execute(any, any));
      final googleMap = tester.widget<GoogleMap>(find.byType(GoogleMap));
      googleMap.markers
          .singleWhere((marker) => marker.markerId.value == 'location1')
          .onTap
          ?.call();
      await tester.pumpAndSettle();

      expect(find.text('沖縄旅行2023'), findsOneWidget);
      expect(find.text('沖縄旅行2024'), findsOneWidget);
      expect(find.text('東京旅行'), findsNothing);
      verify(mockGetTripSummariesUsecase.execute('group1', {'trip1', 'trip2'}))
          .called(1);
    });

    testWidgets('ピンの旅行概要取得に失敗したら一覧から再試行できる', (tester) async {
      const group = GroupDto(
        id: 'group1',
        ownerId: 'owner',
        name: '家族',
        members: [],
      );
      const location = LocationDto(
        id: 'location1',
        tripId: 'trip1',
        groupId: 'group1',
        latitude: 26.217,
        longitude: 127.719,
        name: '首里城',
      );
      when(mockGetGroupsWithMembersUsecase.execute(testMember))
          .thenAnswer((_) async => const [group]);
      when(mockGetLocationsInBoundsUsecase.execute('group1', any))
          .thenAnswer((_) async => const [location]);
      when(mockGetTripSummariesUsecase.execute('group1', any))
          .thenThrow(TestException('取得失敗'));

      await tester.pumpWidget(buildTestWidget(isTestEnvironment: false));
      await tester.pumpAndSettle();

      await showViewport(tester);
      tester
          .widget<GoogleMap>(find.byType(GoogleMap))
          .markers
          .single
          .onTap
          ?.call();
      await tester.pumpAndSettle();
      expect(find.text('旅行情報の取得に失敗しました'), findsOneWidget);
      when(mockGetTripSummariesUsecase.execute('group1', any))
          .thenAnswer((_) async => const []);
      await tester.tap(find.text('再試行'));
      await tester.pumpAndSettle();
      expect(find.text('この場所を訪問した旅行はありません'), findsOneWidget);
    });

    testWidgets('地図上で別グループへ切り替えると詳細を閉じて対象ピンだけを表示する', (tester) async {
      const groups = [
        GroupDto(id: 'group1', ownerId: 'owner', name: '家族', members: []),
        GroupDto(id: 'group2', ownerId: 'owner', name: '友人', members: []),
      ];
      const group1Location = LocationDto(
        id: 'location1',
        tripId: 'trip1',
        groupId: 'group1',
        latitude: 26.217,
        longitude: 127.719,
        name: '首里城',
      );
      const trip = TripEntryDto(
        id: 'trip1',
        groupId: 'group1',
        year: 2024,
        name: '沖縄旅行2024',
      );
      when(mockGetGroupsWithMembersUsecase.execute(testMember))
          .thenAnswer((_) async => groups);
      when(mockGetLocationsInBoundsUsecase.execute('group1', any))
          .thenAnswer((_) async => const [group1Location]);
      when(mockGetLocationsInBoundsUsecase.execute('group2', any))
          .thenAnswer((_) async => const []);
      when(mockGetTripSummariesUsecase.execute('group1', any))
          .thenAnswer((_) async => const [trip]);
      when(mockGetTripSummariesUsecase.execute('group2', any))
          .thenAnswer((_) async => const []);

      await tester.pumpWidget(buildTestWidget(isTestEnvironment: false));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('map_group_list')), findsOneWidget);

      await tester.tap(find.text('家族'));
      await tester.pumpAndSettle();

      await showViewport(tester);
      final googleMap = tester.widget<GoogleMap>(find.byType(GoogleMap));
      expect(googleMap.markers.map((marker) => marker.markerId.value), [
        'location1',
      ]);
      googleMap.markers
          .singleWhere((marker) => marker.markerId.value == 'location1')
          .onTap
          ?.call();
      await tester.pumpAndSettle();

      expect(find.text('沖縄旅行2024'), findsOneWidget);

      await tester.tap(find.byKey(const Key('map_group_selector')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('友人').last);
      await tester.pumpAndSettle();

      await showViewport(tester);
      final switchedGoogleMap = tester.widget<GoogleMap>(
        find.byType(GoogleMap),
      );
      expect(switchedGoogleMap.markers, isEmpty);
      expect(find.text('沖縄旅行2024'), findsNothing);
      expect(find.text('この表示範囲には訪問場所がありません'), findsOneWidget);
      verify(mockGetLocationsInBoundsUsecase.execute('group1', any)).called(1);
      verify(mockGetLocationsInBoundsUsecase.execute('group2', any)).called(1);
      verify(mockGetTripSummariesUsecase.execute('group1', any)).called(1);
      verifyNever(mockGetTripSummariesUsecase.execute('group2', any));
    });

    testWidgets('旅行名タップで地図上に旅行編集を開き閉じると選択中の地図へ戻る', (tester) async {
      const group = GroupDto(
        id: 'group1',
        ownerId: 'owner',
        name: '家族',
        members: [],
      );
      const location = LocationDto(
        id: 'location1',
        tripId: 'trip1',
        groupId: 'group1',
        latitude: 26.217,
        longitude: 127.719,
        name: '首里城',
      );
      const trip = TripEntryDto(
        id: 'trip1',
        groupId: 'group1',
        year: 2024,
        name: '沖縄旅行2024',
      );
      when(mockGetGroupsWithMembersUsecase.execute(testMember))
          .thenAnswer((_) async => const [group]);
      when(mockGetLocationsInBoundsUsecase.execute('group1', any))
          .thenAnswer((_) async => const [location]);
      when(mockGetTripSummariesUsecase.execute('group1', any))
          .thenAnswer((_) async => const [trip]);
      when(mockGetTripEntryByIdUsecase.execute('trip1'))
          .thenAnswer((_) async => trip);

      await tester.pumpWidget(buildTestWidget(isTestEnvironment: false));
      await tester.pumpAndSettle();
      await showViewport(tester);
      final googleMap = tester.widget<GoogleMap>(find.byType(GoogleMap));
      googleMap.markers.single.onTap?.call();
      await tester.pumpAndSettle();
      await tester.tap(find.text('沖縄旅行2024'));
      await tester.pumpAndSettle();

      expect(find.byType(TripEditModal), findsOneWidget);

      await tester.tap(find.text('キャンセル'));
      await tester.pumpAndSettle();

      expect(find.byType(TripEditModal), findsNothing);
      expect(find.text('首里城'), findsOneWidget);
      expect(find.text('沖縄旅行2024'), findsOneWidget);
    });

    testWidgets('旅行詳細の取得中は連続タップと再読み込みを開始しない', (tester) async {
      const location = LocationDto(
        id: 'location1',
        tripId: 'trip1',
        groupId: 'group1',
        latitude: 26.217,
        longitude: 127.719,
        name: '首里城',
      );
      const trip = TripEntryDto(
        id: 'trip1',
        groupId: 'group1',
        year: 2024,
        name: '沖縄旅行2024',
      );
      final tripDetailCompleter = Completer<TripEntryDto?>();
      when(mockGetLocationsInBoundsUsecase.execute('group1', any))
          .thenAnswer((_) async => const [location]);
      when(mockGetTripSummariesUsecase.execute('group1', any))
          .thenAnswer((_) async => const [trip]);
      when(mockGetTripEntryByIdUsecase.execute('trip1'))
          .thenAnswer((_) => tripDetailCompleter.future);

      await tester.pumpWidget(buildTestWidget(isTestEnvironment: false));
      await tester.pumpAndSettle();
      await showViewport(tester);
      final googleMap = tester.widget<GoogleMap>(find.byType(GoogleMap));
      googleMap.markers.single.onTap?.call();
      await tester.pumpAndSettle();

      await tester.tap(find.text('沖縄旅行2024'));
      await tester.tap(find.text('沖縄旅行2024'));
      await tester.tap(find.byKey(const Key('map_reload_button')));
      await tester.pump();

      tripDetailCompleter.complete(trip);
      await tester.pumpAndSettle();

      verify(mockGetTripEntryByIdUsecase.execute('trip1')).called(1);
      verify(mockGetLocationsInBoundsUsecase.execute('group1', any)).called(1);
      verify(mockGetTripSummariesUsecase.execute('group1', any)).called(1);
      expect(find.byType(TripEditModal), findsOneWidget);
    });

    testWidgets('旅行詳細の取得中は別グループへの切り替えを開始しない', (tester) async {
      const groups = [
        GroupDto(id: 'group1', ownerId: 'owner', name: '家族', members: []),
        GroupDto(id: 'group2', ownerId: 'owner', name: '友人', members: []),
      ];
      const location = LocationDto(
        id: 'location1',
        tripId: 'trip1',
        groupId: 'group1',
        latitude: 26.217,
        longitude: 127.719,
        name: '首里城',
      );
      const trip = TripEntryDto(
        id: 'trip1',
        groupId: 'group1',
        year: 2024,
        name: '沖縄旅行2024',
      );
      final tripDetailCompleter = Completer<TripEntryDto?>();
      when(mockGetGroupsWithMembersUsecase.execute(testMember))
          .thenAnswer((_) async => groups);
      when(mockGetLocationsInBoundsUsecase.execute('group1', any))
          .thenAnswer((_) async => const [location]);
      when(mockGetLocationsInBoundsUsecase.execute('group2', any))
          .thenAnswer((_) async => const []);
      when(mockGetTripSummariesUsecase.execute('group1', any))
          .thenAnswer((_) async => const [trip]);
      when(mockGetTripSummariesUsecase.execute('group2', any))
          .thenAnswer((_) async => const []);
      when(mockGetTripEntryByIdUsecase.execute('trip1'))
          .thenAnswer((_) => tripDetailCompleter.future);

      await tester.pumpWidget(buildTestWidget(isTestEnvironment: false));
      await tester.pumpAndSettle();
      await tester.tap(find.text('家族'));
      await tester.pumpAndSettle();
      await showViewport(tester);
      final googleMap = tester.widget<GoogleMap>(find.byType(GoogleMap));
      googleMap.markers.single.onTap?.call();
      await tester.pumpAndSettle();
      await tester.tap(find.text('沖縄旅行2024'));
      await tester.tap(find.byKey(const Key('map_group_selector')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('友人').last);
      await tester.pump();

      tripDetailCompleter.complete(trip);
      await tester.pumpAndSettle();

      verifyNever(mockGetLocationsInBoundsUsecase.execute('group2', any));
      verifyNever(mockGetTripSummariesUsecase.execute('group2', any));
      expect(find.byType(TripEditModal), findsOneWidget);
    });

    testWidgets('地図データの再読み込み中は旅行詳細の取得を開始しない', (tester) async {
      const location = LocationDto(
        id: 'location1',
        tripId: 'trip1',
        groupId: 'group1',
        latitude: 26.217,
        longitude: 127.719,
        name: '首里城',
      );
      const trip = TripEntryDto(
        id: 'trip1',
        groupId: 'group1',
        year: 2024,
        name: '沖縄旅行2024',
      );
      final locationsCompleter = Completer<List<LocationDto>>();
      final tripsCompleter = Completer<List<TripEntryDto>>();
      var locationsLoadCount = 0;
      var tripsLoadCount = 0;
      when(mockGetLocationsInBoundsUsecase.execute('group1', any))
          .thenAnswer((_) {
            locationsLoadCount++;
            if (locationsLoadCount == 1) {
              return Future.value(const [location]);
            }
            return locationsCompleter.future;
          });
      when(mockGetTripSummariesUsecase.execute('group1', any)).thenAnswer((_) {
        tripsLoadCount++;
        if (tripsLoadCount == 1) {
          return Future.value(const [trip]);
        }
        return tripsCompleter.future;
      });
      when(mockGetTripEntryByIdUsecase.execute('trip1'))
          .thenAnswer((_) async => trip);

      await tester.pumpWidget(buildTestWidget(isTestEnvironment: false));
      await tester.pumpAndSettle();
      await showViewport(tester);
      final googleMap = tester.widget<GoogleMap>(find.byType(GoogleMap));
      googleMap.markers.single.onTap?.call();
      await tester.pumpAndSettle();
      final bottomSheet = tester.widget<MapPinBottomSheet>(
        find.byType(MapPinBottomSheet),
      );

      await tester.tap(find.byKey(const Key('map_reload_button')));
      await tester.pump();
      bottomSheet.onTripTapped(trip);
      await tester.pump();

      locationsCompleter.complete(const [location]);
      tripsCompleter.complete(const [trip]);
      await tester.pumpAndSettle();

      verifyNever(mockGetTripEntryByIdUsecase.execute('trip1'));
      expect(find.byType(TripEditModal), findsNothing);
    });

    testWidgets('再読み込み後の旅行概要が未取得でも別グループへ切り替えられる', (tester) async {
      const groups = [
        testGroup,
        GroupDto(id: 'group2', ownerId: 'owner', name: '友人', members: []),
      ];
      const location = LocationDto(
        id: 'location1',
        tripId: 'trip1',
        groupId: 'group1',
        latitude: 26.217,
        longitude: 127.719,
        name: '首里城',
      );
      const trip = TripEntryDto(
        id: 'trip1',
        groupId: 'group1',
        year: 2024,
        name: '沖縄旅行2024',
      );
      when(mockGetGroupsWithMembersUsecase.execute(testMember))
          .thenAnswer((_) async => groups);
      when(mockGetLocationsInBoundsUsecase.execute('group1', any))
          .thenAnswer((_) async => [location]);
      when(mockGetTripSummariesUsecase.execute('group1', any))
          .thenAnswer((_) async => [trip]);

      await tester.pumpWidget(buildTestWidget(isTestEnvironment: false));
      await tester.pumpAndSettle();
      await tester.tap(find.text('家族'));
      await tester.pumpAndSettle();
      await showViewport(tester);
      tester
          .widget<GoogleMap>(find.byType(GoogleMap))
          .markers
          .single
          .onTap
          ?.call();
      await tester.pumpAndSettle();
      expect(find.text('沖縄旅行2024'), findsOneWidget);

      final pending = Completer<List<TripEntryDto>>();
      when(mockGetTripSummariesUsecase.execute('group1', any))
          .thenAnswer((_) => pending.future);
      await tester.tap(find.byKey(const Key('map_reload_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('map_group_selector')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('友人').last);
      await tester.pumpAndSettle();

      pending.complete([trip]);
      await tester.pumpAndSettle();
      expect(find.text('友人'), findsOneWidget);
      expect(find.byType(MapPinBottomSheet), findsNothing);
    });

    testWidgets('地図で旅行を更新すると年表の旅行データを再取得対象にする', (tester) async {
      const location = LocationDto(
        id: 'location1',
        tripId: 'trip1',
        groupId: 'group1',
        latitude: 26.217,
        longitude: 127.719,
        name: '首里城',
      );
      const trip = TripEntryDto(
        id: 'trip1',
        groupId: 'group1',
        year: 2024,
        name: '沖縄旅行2024',
      );
      when(mockGetLocationsInBoundsUsecase.execute('group1', any))
          .thenAnswer((_) async => const [location]);
      when(mockGetTripSummariesUsecase.execute('group1', any))
          .thenAnswer((_) async => const [trip]);
      when(mockGetTripEntryByIdUsecase.execute('trip1'))
          .thenAnswer((_) async => trip);
      when(mockUpdateTripEntryUsecase.execute(any)).thenAnswer((_) async {});

      await tester.pumpWidget(buildTestWidget(isTestEnvironment: false));
      await tester.pumpAndSettle();

      await showViewport(tester);
      final googleMap = tester.widget<GoogleMap>(find.byType(GoogleMap));
      googleMap.markers.single.onTap?.call();
      await tester.pumpAndSettle();
      await tester.tap(find.text('沖縄旅行2024'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, '沖縄旅行2024'),
        '更新後の沖縄旅行',
      );
      await tester.tap(find.text('更新'));
      await tester.pumpAndSettle();

      verify(mockUpdateTripEntryUsecase.execute(any)).called(1);
    });

    testWidgets('地図上の再読み込みアイコンから表示範囲内の訪問場所を再取得できる', (tester) async {
      const location = LocationDto(
        id: 'location1',
        tripId: 'trip1',
        groupId: 'group1',
        latitude: 26.217,
        longitude: 127.719,
        name: '首里城',
      );
      when(mockGetLocationsInBoundsUsecase.execute('group1', any))
          .thenThrow(TestException('取得失敗'));
      await tester.pumpWidget(buildTestWidget(isTestEnvironment: false));
      await tester.pumpAndSettle();
      await showViewport(tester);
      expect(find.text('訪問場所の取得に失敗しました'), findsOneWidget);
      when(mockGetLocationsInBoundsUsecase.execute('group1', any))
          .thenAnswer((_) async => const [location]);

      await tester.tap(find.byKey(const Key('map_reload_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('map_data_load_error')), findsNothing);
      verify(mockGetLocationsInBoundsUsecase.execute('group1', any)).called(2);
      verifyNever(mockGetTripSummariesUsecase.execute(any, any));
    });

    testWidgets('旅行名タップ時に旅行が存在しない場合はエラーを表示する', (tester) async {
      const group = GroupDto(
        id: 'group1',
        ownerId: 'owner',
        name: '家族',
        members: [],
      );
      const location = LocationDto(
        id: 'location1',
        tripId: 'trip1',
        groupId: 'group1',
        latitude: 26.217,
        longitude: 127.719,
        name: '首里城',
      );
      const trip = TripEntryDto(
        id: 'trip1',
        groupId: 'group1',
        year: 2024,
        name: '沖縄旅行2024',
      );
      when(mockGetGroupsWithMembersUsecase.execute(testMember))
          .thenAnswer((_) async => const [group]);
      when(mockGetLocationsInBoundsUsecase.execute('group1', any))
          .thenAnswer((_) async => const [location]);
      when(mockGetTripSummariesUsecase.execute('group1', any))
          .thenAnswer((_) async => const [trip]);

      await tester.pumpWidget(buildTestWidget(isTestEnvironment: false));
      await tester.pumpAndSettle();
      await showViewport(tester);
      final googleMap = tester.widget<GoogleMap>(find.byType(GoogleMap));
      googleMap.markers.single.onTap?.call();
      await tester.pumpAndSettle();
      await tester.tap(find.text('沖縄旅行2024'));
      await tester.pumpAndSettle();

      expect(find.text('指定された旅行が見つかりませんでした'), findsOneWidget);
    });

    testWidgets('旅行名タップ時に旅行詳細の取得が失敗した場合は取得エラーを表示する', (tester) async {
      const location = LocationDto(
        id: 'location1',
        tripId: 'trip1',
        groupId: 'group1',
        latitude: 26.217,
        longitude: 127.719,
        name: '首里城',
      );
      const trip = TripEntryDto(
        id: 'trip1',
        groupId: 'group1',
        year: 2024,
        name: '沖縄旅行2024',
      );
      when(mockGetLocationsInBoundsUsecase.execute('group1', any))
          .thenAnswer((_) async => const [location]);
      when(mockGetTripSummariesUsecase.execute('group1', any))
          .thenAnswer((_) async => const [trip]);
      when(mockGetTripEntryByIdUsecase.execute('trip1'))
          .thenThrow(TestException('旅行詳細取得失敗'));

      await tester.pumpWidget(buildTestWidget(isTestEnvironment: false));
      await tester.pumpAndSettle();
      await showViewport(tester);
      final googleMap = tester.widget<GoogleMap>(find.byType(GoogleMap));
      googleMap.markers.single.onTap?.call();
      await tester.pumpAndSettle();
      await tester.tap(find.text('沖縄旅行2024'));
      await tester.pumpAndSettle();

      expect(find.text('旅行情報の取得に失敗しました'), findsOneWidget);
      expect(find.text('指定された旅行が見つかりませんでした'), findsNothing);
    });
  });
}
