import 'package:memora/application/queries/trip/map_trip_summary_query_service.dart';
import 'package:memora/composition_root/factories/query_service_factory.dart';
import 'package:memora/composition_root/providers/app_providers.dart';
import 'package:memora/core/models/geographic_bounds.dart';
import 'package:memora/core/time/app_clock.dart';
import 'package:memora/presentation/notifiers/map/map_visit_session.dart';
import 'package:memora/composition_root/providers/calendar_itinerary_providers.dart';
import 'package:memora/presentation/shared/map_views/google_map_view_builder.dart';
import 'package:memora/presentation/shared/map_views/placeholder_map_view_builder.dart';
import 'package:memora/composition_root/providers/group_providers.dart';
import 'package:memora/composition_root/providers/trip_providers.dart';

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:memora/application/dtos/group/group_dto.dart';
import 'package:memora/composition_root/providers/location_providers.dart';
import 'package:memora/application/usecases/location/get_current_location_usecase.dart';
import 'package:memora/core/models/coordinate.dart';
import 'package:memora/application/dtos/member/member_dto.dart';
import 'package:memora/application/dtos/trip/location_dto.dart';
import 'package:memora/application/dtos/trip/trip_entry_dto.dart';
import 'package:memora/application/usecases/group/get_groups_with_members_usecase.dart';
import 'package:memora/application/usecases/trip/get_latest_trip_location_usecase.dart';
import 'package:memora/application/usecases/trip/get_locations_in_area_usecase.dart';
import 'package:memora/application/usecases/trip/get_map_trip_summaries_usecase.dart';
import 'package:memora/application/usecases/trip/get_trip_entry_by_id_usecase.dart';
import 'package:memora/application/usecases/trip/update_trip_entry_usecase.dart';
import 'package:memora/presentation/features/map/map_pin_bottom_sheet.dart';
import 'package:memora/presentation/features/map/map_screen.dart';
import 'package:memora/presentation/features/trip/trip_edit_modal.dart';
import 'package:memora/presentation/notifiers/member/current_member_notifier.dart';
import 'package:memora/presentation/shared/map_views/placeholder_map_view.dart';
import 'package:memora/presentation/shared/sheets/location_detail_bottom_sheet.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../../../../helpers/fake_current_member_notifier.dart';
import '../../../../helpers/test_exception.dart';
import '../../shared/map_views/location_map_view_test.mocks.dart'
    show MockGoogleMapController;
import 'map_screen_test.mocks.dart';

@GenerateMocks([
  GetGroupsWithMembersUsecase,
  GetCurrentLocationUsecase,
  GetLatestTripLocationUsecase,
  GetLocationsInAreaUsecase,
  GetMapTripSummariesUsecase,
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
    late MockGetLocationsInAreaUsecase mockGetLocationsInAreaUsecase;
    late MockGetMapTripSummariesUsecase mockGetMapTripSummariesUsecase;
    late MockGetTripEntryByIdUsecase mockGetTripEntryByIdUsecase;
    late MockUpdateTripEntryUsecase mockUpdateTripEntryUsecase;

    setUp(() {
      mockGetGroupsWithMembersUsecase = MockGetGroupsWithMembersUsecase();
      mockGetLocationsInAreaUsecase = MockGetLocationsInAreaUsecase();
      mockGetMapTripSummariesUsecase = MockGetMapTripSummariesUsecase();
      mockGetTripEntryByIdUsecase = MockGetTripEntryByIdUsecase();
      mockUpdateTripEntryUsecase = MockUpdateTripEntryUsecase();
      when(mockGetGroupsWithMembersUsecase.execute(testMember))
          .thenAnswer((_) async => const [testGroup]);
      when(mockGetLocationsInAreaUsecase.execute(any, any)).thenAnswer(
        (_) async => (locations: const <LocationDto>[], isComplete: true),
      );
      when(mockGetMapTripSummariesUsecase.execute(any, any))
          .thenAnswer((_) async => const []);
      when(mockGetTripEntryByIdUsecase.execute(any))
          .thenAnswer((_) async => null);
    });

    Widget buildTestWidget({bool isTestEnvironment = true}) {
      final latestLocation = MockGetLatestTripLocationUsecase();
      when(latestLocation.execute(any)).thenAnswer((_) async => null);
      final currentLocation = MockGetCurrentLocationUsecase();
      when(
        currentLocation.executeIfPermitted(),
      ).thenAnswer((_) async => const Coordinate(latitude: 35, longitude: 139));
      return ProviderScope(
        overrides: [
          getLatestTripLocationUsecaseProvider.overrideWithValue(
            latestLocation,
          ),
          getCurrentLocationUsecaseProvider.overrideWithValue(currentLocation),
          captureCalendarTripChangeProvider.overrideWithValue(
            () => (_, _, {groupId}) async {},
          ),
          getGroupsWithMembersUsecaseProvider.overrideWithValue(
            mockGetGroupsWithMembersUsecase,
          ),
          getLocationsInAreaUsecaseProvider.overrideWithValue(
            mockGetLocationsInAreaUsecase,
          ),
          getMapTripSummariesUsecaseProvider.overrideWithValue(
            mockGetMapTripSummariesUsecase,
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

    Future<void> showViewport(WidgetTester tester) async {
      final controller = MockGoogleMapController();
      when(controller.getVisibleRegion()).thenAnswer(
        (_) async => LatLngBounds(
          southwest: const LatLng(24, 125),
          northeast: const LatLng(37, 141),
        ),
      );
      when(controller.animateCamera(any)).thenAnswer((_) async {});
      final map = tester.widget<GoogleMap>(find.byType(GoogleMap));
      map.onMapCreated!(controller);
      await tester.pumpAndSettle();
    }

    test('地図を開き直すと訪問場所と旅行概要を再取得する', () async {
      final clock = _MapClock();
      final summaries = _MapTripSummaryQuery();
      final container = ProviderContainer.test(
        overrides: [
          appClockProvider.overrideWithValue(clock),
          currentMemberNotifierProvider.overrideWith(
            () => FakeCurrentMemberNotifier.loaded(testMember),
          ),
          getLocationsInAreaUsecaseProvider.overrideWithValue(
            mockGetLocationsInAreaUsecase,
          ),
          mapTripSummaryQueryServiceProvider.overrideWithValue(summaries),
        ],
      );
      const bounds = GeographicBounds(
        south: 35,
        north: 35.1,
        west: 139,
        east: 139.1,
      );

      Future<void> load() async {
        await container
            .read(mapVisitSessionProvider)
            .locations
            .load('group1', bounds);
        await container.read(getMapTripSummariesUsecaseProvider).execute(
          'group1',
          {'trip1'},
        );
      }

      final first = container.listen(mapVisitSessionProvider, (_, _) {});
      await load();
      clock.time = clock.time.add(const Duration(hours: 1));
      await load();
      verify(mockGetLocationsInAreaUsecase.execute('group1', any)).called(1);
      expect(summaries.calls, 1);
      first.close();
      await container.pump();

      container.listen(mapVisitSessionProvider, (_, _) {});
      await load();

      verify(mockGetLocationsInAreaUsecase.execute('group1', any)).called(1);
      expect(summaries.calls, 2);
    });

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
      when(mockGetLocationsInAreaUsecase.execute('group2', any))
          .thenAnswer((_) async => (locations: locations, isComplete: true));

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
      verify(mockGetLocationsInAreaUsecase.execute('group2', any)).called(1);
      verifyNever(mockGetMapTripSummariesUsecase.execute('group2', any));
      verifyNever(mockGetLocationsInAreaUsecase.execute('group1', any));
      verifyNever(mockGetMapTripSummariesUsecase.execute('group1', any));
    });

    testWidgets('訪問場所取得後も初期カメラ位置と閉じた詳細を維持する', (tester) async {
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
      when(mockGetLocationsInAreaUsecase.execute('group1', any))
          .thenAnswer((_) async => (locations: locations, isComplete: true));

      await tester.pumpWidget(buildTestWidget(isTestEnvironment: false));
      await tester.pumpAndSettle();
      await showViewport(tester);

      final googleMap = tester.widget<GoogleMap>(find.byType(GoogleMap));
      final initialPosition = googleMap.initialCameraPosition;

      expect(initialPosition.target.latitude, 35);
      expect(initialPosition.target.longitude, 139);
      expect(find.byType(LocationDetailBottomSheet), findsNothing);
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
      when(mockGetLocationsInAreaUsecase.execute('group1', any))
          .thenAnswer((_) async => (locations: locations, isComplete: true));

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
      when(mockGetLocationsInAreaUsecase.execute('group1', any))
          .thenAnswer((_) async => (locations: locations, isComplete: true));
      when(mockGetMapTripSummariesUsecase.execute('group1', any)).thenAnswer(
        (call) async => trips
            .where(
              (trip) => (call.positionalArguments[1] as Set<String>).contains(
                trip.id,
              ),
            )
            .toList(),
      );

      await tester.pumpWidget(buildTestWidget(isTestEnvironment: false));
      await tester.pumpAndSettle();
      await showViewport(tester);

      verifyNever(mockGetMapTripSummariesUsecase.execute(any, any));
      final googleMap = tester.widget<GoogleMap>(find.byType(GoogleMap));
      googleMap.markers
          .singleWhere((marker) => marker.markerId.value == 'location1')
          .onTap
          ?.call();
      await tester.pumpAndSettle();

      expect(find.text('沖縄旅行2023'), findsOneWidget);
      expect(find.text('沖縄旅行2024'), findsOneWidget);
      expect(find.text('東京旅行'), findsNothing);
      verify(
        mockGetMapTripSummariesUsecase.execute('group1', {'trip1', 'trip2'}),
      ).called(1);
    });

    testWidgets('旅行取得失敗時は画面上にエラーを表示する', (tester) async {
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
      when(mockGetLocationsInAreaUsecase.execute('group1', any)).thenAnswer(
        (_) async => (locations: const [location], isComplete: true),
      );
      when(mockGetMapTripSummariesUsecase.execute('group1', any))
          .thenThrow(TestException('取得失敗'));

      await tester.pumpWidget(buildTestWidget(isTestEnvironment: false));
      await tester.pumpAndSettle();
      await showViewport(tester);

      expect(find.text('旅行情報の取得に失敗しました'), findsNothing);
      final map = tester.widget<GoogleMap>(find.byType(GoogleMap));
      map.markers.single.onTap!.call();
      await tester.pumpAndSettle();
      expect(find.text('旅行情報の取得に失敗しました'), findsOneWidget);
      expect(find.byKey(const Key('map_data_retry_button')), findsNothing);
    });

    testWidgets('表示範囲を取得できなかったら再読み込みで地図から取り直せる', (tester) async {
      await tester.pumpWidget(buildTestWidget(isTestEnvironment: false));
      await tester.pumpAndSettle();
      final controller = MockGoogleMapController();
      when(controller.getVisibleRegion()).thenThrow(TestException('地図の準備中'));
      final map = tester.widget<GoogleMap>(find.byType(GoogleMap));
      map.onMapCreated!(controller);
      await tester.pumpAndSettle();
      expect(find.text('訪問場所の取得に失敗しました'), findsOneWidget);

      when(controller.getVisibleRegion()).thenAnswer(
        (_) async => LatLngBounds(
          southwest: const LatLng(35.0, 139.0),
          northeast: const LatLng(35.5, 139.5),
        ),
      );
      await tester.tap(find.byKey(const Key('map_reload_button')));
      await tester.pumpAndSettle();

      expect(find.text('この表示範囲には訪問場所がありません'), findsOneWidget);
      verify(mockGetLocationsInAreaUsecase.execute('group1', any)).called(1);
    });

    testWidgets('訪問場所取得失敗時は画面上にエラーを表示する', (tester) async {
      when(mockGetLocationsInAreaUsecase.execute('group1', any))
          .thenThrow(TestException('取得失敗'));

      await tester.pumpWidget(buildTestWidget(isTestEnvironment: false));
      await tester.pumpAndSettle();
      await showViewport(tester);

      expect(find.text('訪問場所の取得に失敗しました'), findsOneWidget);
      expect(find.text('この表示範囲には訪問場所がありません'), findsNothing);
      expect(find.byKey(const Key('map_data_retry_button')), findsNothing);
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
      when(mockGetLocationsInAreaUsecase.execute('group1', any)).thenAnswer(
        (_) async => (locations: const [group1Location], isComplete: true),
      );
      when(mockGetLocationsInAreaUsecase.execute('group2', any)).thenAnswer(
        (_) async => (locations: const <LocationDto>[], isComplete: true),
      );
      when(mockGetMapTripSummariesUsecase.execute('group1', any))
          .thenAnswer((_) async => const [trip]);
      when(mockGetMapTripSummariesUsecase.execute('group2', any))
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
      verify(mockGetLocationsInAreaUsecase.execute('group1', any)).called(1);
      verify(mockGetLocationsInAreaUsecase.execute('group2', any)).called(1);
      verify(mockGetMapTripSummariesUsecase.execute('group1', any)).called(1);
      verifyNever(mockGetMapTripSummariesUsecase.execute('group2', any));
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
      when(mockGetLocationsInAreaUsecase.execute('group1', any)).thenAnswer(
        (_) async => (locations: const [location], isComplete: true),
      );
      when(mockGetMapTripSummariesUsecase.execute('group1', any))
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
      when(mockGetLocationsInAreaUsecase.execute('group1', any)).thenAnswer(
        (_) async => (locations: const [location], isComplete: true),
      );
      when(mockGetMapTripSummariesUsecase.execute('group1', any))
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
      verify(mockGetLocationsInAreaUsecase.execute('group1', any)).called(1);
      verify(mockGetMapTripSummariesUsecase.execute('group1', any)).called(1);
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
      when(mockGetLocationsInAreaUsecase.execute('group1', any)).thenAnswer(
        (_) async => (locations: const [location], isComplete: true),
      );
      when(mockGetLocationsInAreaUsecase.execute('group2', any)).thenAnswer(
        (_) async => (locations: const <LocationDto>[], isComplete: true),
      );
      when(mockGetMapTripSummariesUsecase.execute('group1', any))
          .thenAnswer((_) async => const [trip]);
      when(mockGetMapTripSummariesUsecase.execute('group2', any))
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

      verifyNever(mockGetLocationsInAreaUsecase.execute('group2', any));
      verifyNever(mockGetMapTripSummariesUsecase.execute('group2', any));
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
      when(mockGetLocationsInAreaUsecase.execute('group1', any)).thenAnswer((
        _,
      ) {
        locationsLoadCount++;
        if (locationsLoadCount == 1) {
          return Future.value((locations: const [location], isComplete: true));
        }
        return locationsCompleter.future.then(
          (locations) => (locations: locations, isComplete: true),
        );
      });
      when(mockGetMapTripSummariesUsecase.execute('group1', any))
          .thenAnswer((_) {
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
      when(mockGetLocationsInAreaUsecase.execute('group1', any)).thenAnswer(
        (_) async => (locations: const [location], isComplete: true),
      );
      when(mockGetMapTripSummariesUsecase.execute('group1', any))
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

    testWidgets('地図上の再読み込みアイコンから一覧を再取得できる', (tester) async {
      const location = LocationDto(
        id: 'location1',
        tripId: 'trip1',
        groupId: 'group1',
        latitude: 26.217,
        longitude: 127.719,
        name: '首里城',
      );
      when(mockGetLocationsInAreaUsecase.execute('group1', any)).thenAnswer(
        (_) async => (locations: const [location], isComplete: true),
      );
      when(mockGetLocationsInAreaUsecase.execute('group1', any))
          .thenThrow(TestException('取得失敗'));

      await tester.pumpWidget(buildTestWidget(isTestEnvironment: false));
      await tester.pumpAndSettle();
      await showViewport(tester);
      when(mockGetLocationsInAreaUsecase.execute('group1', any)).thenAnswer(
        (_) async => (locations: const [location], isComplete: true),
      );

      await tester.tap(find.byKey(const Key('map_reload_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('map_data_load_error')), findsNothing);
      verify(mockGetLocationsInAreaUsecase.execute('group1', any)).called(2);
    });

    testWidgets('同じ座標の訪問場所の名前を再取得すると開いているピンの見出しも変わる', (tester) async {
      const location = LocationDto(
        id: 'location1',
        tripId: 'trip1',
        groupId: 'group1',
        latitude: 26.217,
        longitude: 127.719,
        name: '変更前の名前',
      );
      when(mockGetLocationsInAreaUsecase.execute('group1', any)).thenAnswer(
        (_) async => (locations: const [location], isComplete: true),
      );
      await tester.pumpWidget(buildTestWidget(isTestEnvironment: false));
      await tester.pumpAndSettle();
      await showViewport(tester);
      final map = tester.widget<GoogleMap>(find.byType(GoogleMap));
      map.markers.single.onTap!.call();
      await tester.pumpAndSettle();
      expect(find.text('変更前の名前'), findsOneWidget);

      when(mockGetLocationsInAreaUsecase.execute('group1', any)).thenAnswer(
        (_) async =>
            (locations: [location.copyWith(name: '変更後の名前')], isComplete: true),
      );
      await tester.tap(find.byKey(const Key('map_reload_button')));
      await tester.pumpAndSettle();
      expect(find.text('変更後の名前'), findsOneWidget);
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
      when(mockGetLocationsInAreaUsecase.execute('group1', any)).thenAnswer(
        (_) async => (locations: const [location], isComplete: true),
      );
      when(mockGetMapTripSummariesUsecase.execute('group1', any))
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
      when(mockGetLocationsInAreaUsecase.execute('group1', any)).thenAnswer(
        (_) async => (locations: const [location], isComplete: true),
      );
      when(mockGetMapTripSummariesUsecase.execute('group1', any))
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

class _MapClock implements AppClock {
  DateTime time = DateTime.utc(2026);

  @override
  DateTime now() => time;

  @override
  Future<void> sync() async {}
}

class _MapTripSummaryQuery implements MapTripSummaryQueryService {
  int calls = 0;

  @override
  Future<({TripEntryDto? trip, bool isComplete})> getTripSummary(
    String groupId,
    String tripId,
  ) async {
    calls++;
    return (trip: null, isComplete: true);
  }
}
