import '../../../../helpers/calendar_group_settings_test_support.dart';

import 'package:memora/presentation/notifiers/calendar/calendar_group_settings_notifier.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:memora/composition_root/providers/android_widget_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memora/application/dtos/group/group_dto.dart';
import 'package:memora/application/dtos/member/member_dto.dart';
import 'package:memora/application/queries/group/group_query_service.dart';
import 'package:memora/application/queries/order_by.dart';
import 'package:memora/application/services/android_widget_cache_storage.dart';
import 'package:memora/application/services/android_widget_update_interval_storage.dart';
import 'package:memora/application/usecases/android_widget/update_android_widget_interval_usecase.dart';
import 'package:memora/composition_root/factories/query_service_factory.dart';
import 'package:memora/presentation/features/setting/settings.dart';
import 'package:memora/presentation/notifiers/member/current_member_notifier.dart';

import '../../../../helpers/fake_current_member_notifier.dart';
import '../../../../helpers/test_exception.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  group('Settings', () {
    testWidgets('設定カテゴリを開閉できる', (tester) async {
      tester.view.physicalSize = const Size(1000, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        _buildTestApp(
          storage: _FakeAndroidWidgetCacheStorage(),
          groups: const [],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('保存先:'), findsNothing);
      expect(find.textContaining('利用可能機能:'), findsNothing);
      expect(find.textContaining('クラウド'), findsNothing);
      for (final entry in {
        'カレンダー': find.text('予定の通知設定'),
        'Androidウィジェット': find.byType(DropdownMenu<AndroidWidgetUpdateInterval>),
        '表示': find.byKey(const Key('theme_mode_setting')),
      }.entries) {
        await tester.scrollUntilVisible(
          entry.value,
          160,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(entry.value.hitTestable(), findsOneWidget);
        await tester.ensureVisible(find.text(entry.key));
        await tester.tap(find.text(entry.key));
        await tester.pumpAndSettle();
        expect(entry.value.hitTestable(), findsNothing);
        await tester.ensureVisible(find.text(entry.key));
        await tester.tap(find.text(entry.key));
        await tester.pumpAndSettle();
        expect(entry.value.hitTestable(), findsOneWidget);
      }
    });

    testWidgets('テーマを端末設定に従う・ダーク・ライトから選択し再起動後も保持する', (tester) async {
      Widget app() => _buildTestApp(
        storage: _FakeAndroidWidgetCacheStorage(),
        groups: const [],
      );
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const Key('theme_mode_setting')),
        160,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const Key('theme_mode_setting')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('端末設定に従う').hitTestable(), findsOneWidget);
      for (final label in ['ダーク', 'ライト', '端末設定に従う', 'ダーク']) {
        await tester.tap(find.byKey(const Key('theme_mode_setting')));
        await tester.pumpAndSettle();
        await tester.tap(find.text(label).last);
        await tester.pumpAndSettle();
        expect(find.text(label).hitTestable(), findsOneWidget);
      }
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const Key('theme_mode_setting')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('ダーク').hitTestable(), findsOneWidget);
    });

    testWidgets('Androidウィジェットの更新間隔は未保存の場合24時間を表示する', (tester) async {
      final intervalStorage = _FakeAndroidWidgetUpdateIntervalStorage();

      await tester.pumpWidget(
        _buildTestApp(
          storage: _FakeAndroidWidgetCacheStorage(),
          intervalStorage: intervalStorage,
          groups: const [],
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('Androidウィジェット')),
        160,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      expect(find.text('更新間隔'), findsOneWidget);
      expect(find.text('24時間'), findsOneWidget);
    });

    testWidgets('Androidウィジェットの更新間隔を変更すると保存して定期更新へ反映する', (tester) async {
      final intervalStorage = _FakeAndroidWidgetUpdateIntervalStorage();
      Duration? registeredFrequency;

      await tester.pumpWidget(
        _buildTestApp(
          storage: _FakeAndroidWidgetCacheStorage(),
          intervalStorage: intervalStorage,
          registerPeriodicUpdateTask: (frequency) async {
            registeredFrequency = frequency;
          },
          groups: const [],
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('Androidウィジェット')),
        160,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(DropdownMenu<AndroidWidgetUpdateInterval>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('6時間').last);
      await tester.pumpAndSettle();

      expect(
        intervalStorage.savedInterval,
        AndroidWidgetUpdateInterval.every6Hours,
      );
      expect(registeredFrequency, const Duration(hours: 6));
    });

    testWidgets('更新間隔の初期取得失敗を表示し再試行できる', (tester) async {
      final intervalStorage = _FakeAndroidWidgetUpdateIntervalStorage(
        loadError: TestException('取得失敗'),
      );

      await tester.pumpWidget(
        _buildTestApp(
          storage: _FakeAndroidWidgetCacheStorage(),
          intervalStorage: intervalStorage,
          groups: const [],
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('Androidウィジェット')),
        160,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      expect(find.text('ウィジェット更新間隔を取得できませんでした'), findsOneWidget);

      intervalStorage.loadError = null;
      await tester.tap(find.text('再試行'));
      await tester.pumpAndSettle();

      expect(find.text('24時間'), findsOneWidget);
    });

    testWidgets('更新間隔の保存失敗時は表示値を維持してSnackbarを表示する', (tester) async {
      final intervalStorage = _FakeAndroidWidgetUpdateIntervalStorage(
        saveError: TestException('保存失敗'),
      );

      await tester.pumpWidget(
        _buildTestApp(
          storage: _FakeAndroidWidgetCacheStorage(),
          intervalStorage: intervalStorage,
          groups: const [],
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('Androidウィジェット')),
        160,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(DropdownMenu<AndroidWidgetUpdateInterval>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('6時間').last);
      await tester.pumpAndSettle();

      expect(find.text('24時間'), findsOneWidget);
      expect(find.text('ウィジェット更新間隔を保存できませんでした'), findsOneWidget);
    });
  });
}

Widget _buildTestApp({
  required _FakeAndroidWidgetCacheStorage storage,
  required List<GroupDto> groups,
  _FakeAndroidWidgetUpdateIntervalStorage? intervalStorage,
  RegisterAndroidWidgetPeriodicUpdateTask? registerPeriodicUpdateTask,
  _FakeGroupQueryService? groupQueryService,
  Widget? home,
}) {
  const member = MemberDto(id: 'member-1', displayName: '太郎');

  return ProviderScope(
    overrides: [
      calendarGroupSettingsNotifierProvider.overrideWith(
        () => TestCalendarGroupSettingsNotifier(
          visible: const {},
          defaultGroupId: null,
          groups: groups,
        ),
      ),
      currentMemberNotifierProvider.overrideWith(
        () => FakeCurrentMemberNotifier.loaded(member),
      ),
      androidWidgetCacheStorageProvider.overrideWithValue(storage),
      androidWidgetUpdateIntervalStorageProvider.overrideWithValue(
        intervalStorage ?? _FakeAndroidWidgetUpdateIntervalStorage(),
      ),
      if (registerPeriodicUpdateTask != null)
        androidWidgetPeriodicUpdateRegistrarProvider.overrideWithValue(
          registerPeriodicUpdateTask,
        ),
      groupQueryServiceProvider.overrideWithValue(
        groupQueryService ?? _FakeGroupQueryService(groups),
      ),
    ],
    child: MaterialApp(home: home ?? const Settings()),
  );
}

class _FakeGroupQueryService implements GroupQueryService {
  @override
  Future<Set<String>> getGroupIdsByMemberId(String memberId) async =>
      groups.map((group) => group.id).toSet();

  @override
  Future<bool> groupExists(String groupId) async =>
      await getGroupWithMembersById(groupId) != null;

  _FakeGroupQueryService(this.groups);

  final List<GroupDto> groups;

  @override
  Future<List<GroupDto>> getGroupsWithMembersByMemberId(
    String memberId, {
    List<OrderBy>? groupsOrderBy,
    List<OrderBy>? membersOrderBy,
  }) async {
    return groups;
  }

  @override
  Future<List<GroupDto>> getManagedGroupsWithMembersByOwnerId(
    String ownerId, {
    List<OrderBy>? groupsOrderBy,
    List<OrderBy>? membersOrderBy,
  }) async {
    return groups;
  }

  @override
  Future<GroupDto?> getGroupWithMembersById(
    String groupId, {
    List<OrderBy>? membersOrderBy,
  }) async {
    return groups.where((group) => group.id == groupId).firstOrNull;
  }
}

class _FakeAndroidWidgetCacheStorage implements AndroidWidgetCacheStorage {
  @override
  Future<void> clear() async {}
  @override
  Future<void> updateWidget() async {}
}

class _FakeAndroidWidgetUpdateIntervalStorage
    implements AndroidWidgetUpdateIntervalStorage {
  _FakeAndroidWidgetUpdateIntervalStorage({this.loadError, this.saveError});

  AndroidWidgetUpdateInterval savedInterval =
      AndroidWidgetUpdateInterval.every24Hours;
  TestException? loadError;
  TestException? saveError;

  @override
  Future<AndroidWidgetUpdateInterval> load() async {
    final error = loadError;
    if (error != null) {
      throw error;
    }
    return savedInterval;
  }

  @override
  Future<void> save(AndroidWidgetUpdateInterval interval) async {
    final error = saveError;
    if (error != null) {
      throw error;
    }
    savedInterval = interval;
  }
}
