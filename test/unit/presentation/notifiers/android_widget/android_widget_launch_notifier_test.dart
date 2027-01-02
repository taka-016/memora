import 'package:memora/composition_root/providers/android_widget_providers.dart';
import 'package:memora/composition_root/providers/app_providers.dart';
import 'package:memora/infrastructure/time/fixed_app_clock.dart';
import 'package:memora/composition_root/providers/group_providers.dart';
import 'package:memora/composition_root/providers/trip_providers.dart';

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memora/application/dtos/group/group_dto.dart';
import 'package:memora/application/dtos/member/member_dto.dart';
import 'package:memora/application/services/android_widget_launch_uri_source.dart';
import 'package:memora/application/usecases/android_widget/watch_android_widget_launch_uri_usecase.dart';
import 'package:memora/application/usecases/group/get_groups_with_members_usecase.dart';
import 'package:memora/application/usecases/trip/get_trip_entry_by_id_usecase.dart';
import 'package:memora/presentation/notifiers/android_widget/android_widget_launch_notifier.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'android_widget_launch_notifier_test.mocks.dart';

@GenerateNiceMocks([
  MockSpec<GetTripEntryByIdUsecase>(),
  MockSpec<GetGroupsWithMembersUsecase>(),
])
class _FakeAndroidWidgetLaunchUriSource
    implements AndroidWidgetLaunchUriSource {
  _FakeAndroidWidgetLaunchUriSource({this.initialUri, this.initialUriFuture});

  final Uri? initialUri;
  final Future<Uri?>? initialUriFuture;
  final controller = StreamController<Uri>.broadcast();

  @override
  Stream<Uri> get clickedUris => controller.stream;

  @override
  Future<Uri?> getInitialUri() {
    return initialUriFuture ?? Future.value(initialUri);
  }
}

void main() {
  const member = MemberDto(id: 'member-1', displayName: 'テストユーザー');
  const testGroup = GroupDto(
    id: 'group-1',
    ownerId: 'member-1',
    name: 'グループ1',
    members: [],
  );

  late MockGetTripEntryByIdUsecase getTripUsecase;
  late MockGetGroupsWithMembersUsecase getGroupsUsecase;

  ProviderContainer createContainer(_FakeAndroidWidgetLaunchUriSource source) {
    return ProviderContainer(
      overrides: [
        androidWidgetDeviceNowProvider.overrideWithValue(
          FixedAppClock(DateTime(2026, 12, 1)).now,
        ),
        appClockProvider.overrideWithValue(
          FixedAppClock(DateTime(2026, 11, 30)),
        ),
        watchAndroidWidgetLaunchUriUsecaseProvider.overrideWithValue(
          WatchAndroidWidgetLaunchUriUsecase(source),
        ),
        getTripEntryByIdUsecaseProvider.overrideWithValue(getTripUsecase),
        getGroupsWithMembersUsecaseProvider.overrideWithValue(getGroupsUsecase),
      ],
    );
  }

  group('AndroidWidgetLaunchNotifier', () {
    test('カレンダーウィジェットの旅程識別子を旅行管理へ変換せず渡す', () async {
      final source = _FakeAndroidWidgetLaunchUriSource(
        initialUri: Uri.parse(
          'memoraWidget://openCalendar?groupId=group-1&date=2026-12-02&tripId=trip-1&itineraryItemId=item',
        ),
      );
      final container = createContainer(source);
      addTearDown(() async {
        container.dispose();
        await source.controller.close();
      });
      when(getGroupsUsecase.execute(member))
          .thenAnswer((_) async => [testGroup]);
      container.read(androidWidgetLaunchNotifierProvider);
      await pumpEventQueue();
      final notifier = container.read(
        androidWidgetLaunchNotifierProvider.notifier,
      );
      await notifier.resolvePendingLaunch(member);
      final destination = notifier.takeResolution(
        member.id,
      ) as AndroidWidgetCalendarLaunchDestination;
      expect(destination.tripId, 'trip-1');
      expect(destination.itineraryItemId, 'item');
      verifyZeroInteractions(getTripUsecase);
    });
    test('グループのない日付・追加URIもカレンダーへ渡す', () async {
      final source = _FakeAndroidWidgetLaunchUriSource(
        initialUri: Uri.parse(
          'memoraWidget://openCalendar?date=2026-11-02&create=true',
        ),
      );
      final container = createContainer(source);
      addTearDown(() async {
        container.dispose();
        await source.controller.close();
      });
      when(getGroupsUsecase.execute(member))
          .thenAnswer((_) async => [testGroup]);
      container.read(androidWidgetLaunchNotifierProvider);
      await pumpEventQueue();
      final notifier = container.read(
        androidWidgetLaunchNotifierProvider.notifier,
      );
      await notifier.resolvePendingLaunch(member);
      final resolution = notifier.takeResolution(
        member.id,
      ) as AndroidWidgetCalendarLaunchDestination;
      expect(resolution.date, DateTime(2026, 11, 2));
      expect(resolution.create, isTrue);
      expect(resolution.groupId, isNull);
    });

    test('端末の日付変更後に前日のウィジェットから追加を開くと端末の今日を渡す', () async {
      final source = _FakeAndroidWidgetLaunchUriSource(
        initialUri: Uri.parse(
          'memoraWidget://openCalendar?date=2026-11-02&create=true&renderedDay=2026-11-30',
        ),
      );
      final container = createContainer(source);
      addTearDown(() async {
        container.dispose();
        await source.controller.close();
      });
      when(getGroupsUsecase.execute(member))
          .thenAnswer((_) async => [testGroup]);
      container.read(androidWidgetLaunchNotifierProvider);
      await pumpEventQueue();

      final notifier = container.read(
        androidWidgetLaunchNotifierProvider.notifier,
      );
      await notifier.resolvePendingLaunch(member);
      final resolution = notifier.takeResolution(
        member.id,
      ) as AndroidWidgetCalendarLaunchDestination;
      expect(resolution.date, DateTime(2026, 12, 1));
      expect(resolution.create, isTrue);
    });

    test('追加要求はURIの元グループを無視して日付だけを渡す', () async {
      final source = _FakeAndroidWidgetLaunchUriSource(
        initialUri: Uri.parse(
          'memoraWidget://openCalendar?groupId=group-1&date=2026-11-02&create=true',
        ),
      );
      final container = createContainer(source);
      addTearDown(() async {
        container.dispose();
        await source.controller.close();
      });
      when(getGroupsUsecase.execute(member))
          .thenAnswer((_) async => [testGroup]);
      container.read(androidWidgetLaunchNotifierProvider);
      await pumpEventQueue();
      final notifier = container.read(
        androidWidgetLaunchNotifierProvider.notifier,
      );
      await notifier.resolvePendingLaunch(member);
      final destination = notifier.takeResolution(
        member.id,
      ) as AndroidWidgetCalendarLaunchDestination;
      expect(destination.groupId, isNull);
      expect(destination.date, DateTime(2026, 11, 2));
      expect(destination.create, isTrue);
      source.controller.add(
        Uri.parse(
          'memoraWidget://openCalendar?groupId=group-1&date=2026-11-02&create=true',
        ),
      );
      await pumpEventQueue();
      await notifier.resolvePendingLaunch(member);
      final second = notifier.takeResolution(
        member.id,
      ) as AndroidWidgetCalendarLaunchDestination;
      expect(second.requestId, greaterThan(destination.requestId));
      verifyNever(getTripUsecase.execute(any));
    });

    test('追加URIに所属外の元グループがあっても既定の保存先で開ける', () async {
      final source = _FakeAndroidWidgetLaunchUriSource(
        initialUri: Uri.parse(
          'memoraWidget://openCalendar?groupId=outside&date=2026-11-02&create=true',
        ),
      );
      final container = createContainer(source);
      addTearDown(() async {
        container.dispose();
        await source.controller.close();
      });
      when(getGroupsUsecase.execute(member))
          .thenAnswer((_) async => [testGroup]);
      container.read(androidWidgetLaunchNotifierProvider);
      await pumpEventQueue();
      final notifier = container.read(
        androidWidgetLaunchNotifierProvider.notifier,
      );
      await notifier.resolvePendingLaunch(member);
      final result = notifier.takeResolution(
        member.id,
      ) as AndroidWidgetCalendarLaunchDestination;
      expect(result.groupId, isNull);
      expect(result.create, isTrue);
    });

    test('予定の編集起動は予定IDと繰り返し対象の日時を渡す', () async {
      final occurrence = DateTime.utc(2026, 11, 2, 9);
      final source = _FakeAndroidWidgetLaunchUriSource(
        initialUri: Uri(
          scheme: 'memoraWidget',
          host: 'openCalendar',
          queryParameters: {
            'groupId': 'group-1',
            'date': '2026-11-02',
            'eventId': 'series',
            'occurrence': occurrence.toIso8601String(),
          },
        ),
      );
      final container = createContainer(source);
      addTearDown(() async {
        container.dispose();
        await source.controller.close();
      });
      when(getGroupsUsecase.execute(member))
          .thenAnswer((_) async => [testGroup]);
      container.read(androidWidgetLaunchNotifierProvider);
      await pumpEventQueue();
      final notifier = container.read(
        androidWidgetLaunchNotifierProvider.notifier,
      );
      await notifier.resolvePendingLaunch(member);
      final destination = notifier.takeResolution(
        member.id,
      ) as AndroidWidgetCalendarLaunchDestination;
      expect(destination.eventId, 'series');
      expect(destination.occurrence, occurrence);
      expect(destination.create, isFalse);
    });

    test('所属していないカレンダーからの起動を拒否する', () async {
      final source = _FakeAndroidWidgetLaunchUriSource(
        initialUri: Uri.parse(
          'memoraWidget://openCalendar?groupId=other&date=2026-11-02',
        ),
      );
      final container = createContainer(source);
      addTearDown(() async {
        container.dispose();
        await source.controller.close();
      });
      when(getGroupsUsecase.execute(member))
          .thenAnswer((_) async => [testGroup]);
      container.read(androidWidgetLaunchNotifierProvider);
      await pumpEventQueue();
      final notifier = container.read(
        androidWidgetLaunchNotifierProvider.notifier,
      );
      await notifier.resolvePendingLaunch(member);
      expect(
        notifier.takeResolution(member.id),
        isA<AndroidWidgetLaunchFailure>(),
      );
    });

    setUp(() {
      getTripUsecase = MockGetTripEntryByIdUsecase();
      getGroupsUsecase = MockGetGroupsWithMembersUsecase();
    });

    test('設定画面を開く初回起動URIを解決して遷移要求を通知する', () async {
      final source = _FakeAndroidWidgetLaunchUriSource(
        initialUri: Uri.parse('memoraWidget://openSettings'),
      );
      final container = createContainer(source);
      addTearDown(() async {
        container.dispose();
        await source.controller.close();
      });

      container.read(androidWidgetLaunchNotifierProvider);
      await pumpEventQueue();
      final notifier = container.read(
        androidWidgetLaunchNotifierProvider.notifier,
      );

      expect(
        container
            .read(androidWidgetLaunchNotifierProvider)
            .isSettingsLaunchPending,
        isTrue,
      );

      await notifier.resolvePendingLaunch(member);

      expect(
        notifier.takeResolution(member.id),
        const AndroidWidgetSettingsLaunchDestination(memberId: 'member-1'),
      );
      verifyNever(getTripUsecase.execute(any));
      verifyNever(getGroupsUsecase.execute(any));
    });

    test('初回起動URIの確認中だけ読み込み中になる', () async {
      final initialUriCompleter = Completer<Uri?>();
      final source = _FakeAndroidWidgetLaunchUriSource(
        initialUriFuture: initialUriCompleter.future,
      );
      final container = ProviderContainer(
        overrides: [
          watchAndroidWidgetLaunchUriUsecaseProvider.overrideWithValue(
            WatchAndroidWidgetLaunchUriUsecase(source),
          ),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await source.controller.close();
      });

      expect(
        container.read(androidWidgetLaunchNotifierProvider).isInitialUriLoading,
        isTrue,
      );

      initialUriCompleter.complete(null);
      await pumpEventQueue();

      expect(
        container.read(androidWidgetLaunchNotifierProvider).isInitialUriLoading,
        isFalse,
      );
    });
  });
}
