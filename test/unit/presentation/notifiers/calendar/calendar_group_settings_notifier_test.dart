import 'package:memora/composition_root/providers/calendar_widget_providers.dart';

import 'dart:async';

import 'package:memora/presentation/notifiers/backup/offline_backup_notifier.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memora/application/models/calendar_group_settings.dart';
import 'package:memora/application/services/calendar_group_settings_storage.dart';
import 'package:memora/application/dtos/group/group_dto.dart';
import 'package:memora/composition_root/providers/calendar_group_settings_providers.dart';
import 'package:memora/composition_root/providers/startup_common_data_providers.dart';
import 'package:memora/presentation/notifiers/startup/startup_common_data_notifier.dart';
import 'package:memora/presentation/notifiers/calendar/calendar_group_settings_notifier.dart';
import 'package:memora/presentation/notifiers/timeline/group_timeline_group_selection_notifier.dart';

import '../../../../helpers/test_exception.dart';

class _Storage implements CalendarGroupSettingsStorage {
  CalendarGroupSettings value = CalendarGroupSettings(
    visibleGroupIds: {'a', 'removed'},
    defaultGroupId: 'b',
  );
  bool failLoad = false;
  bool failSave = false;
  Completer<CalendarGroupSettings>? pending;
  @override
  Future<CalendarGroupSettings> load(String ownerId) {
    if (failLoad) throw TestException('読込失敗');
    return pending?.future ?? Future.value(value);
  }

  @override
  Future<void> save(String ownerId, CalendarGroupSettings settings) async {
    if (failSave) throw TestException('保存失敗');
    value = settings;
  }
}

class _RestoringBackup extends OfflineBackupNotifier {
  @override
  OfflineBackupState build() => const OfflineBackupState();
  void begin() {
    state = const OfflineBackupState(isWorking: true, isRestoring: true);
  }
}

class _StartupCommonData extends StartupCommonDataNotifier {
  @override
  StartupCommonDataState build() => StartupCommonDataState();

  void confirmGroups() {
    state = StartupCommonDataState(groupsConfirmed: true);
  }
}

void main() {
  late ProviderContainer container;
  late _Storage storage;
  var widgetUpdates = 0;
  String? widgetScope;
  Future<bool> setWidgetScope(String? scope) async {
    final changed = widgetScope != scope;
    widgetScope = scope;
    return changed;
  }

  setUp(() {
    storage = _Storage();
    widgetUpdates = 0;
    widgetScope = null;
    container = ProviderContainer(
      overrides: [
        calendarWidgetGroupsChangedProvider.overrideWithValue(() async {
          widgetUpdates++;
        }),
        prepareCalendarWidgetRefreshProvider.overrideWithValue(setWidgetScope),
        calendarSettingsOwnerProvider.overrideWithValue('online:self'),
        calendarSettingsMemberIdProvider.overrideWithValue('self'),
        calendarGroupSettingsStorageProvider.overrideWithValue(storage),
      ],
    );
    container.listen(calendarGroupSettingsNotifierProvider, (_, _) {});
    addTearDown(container.dispose);
  });
  Future<void> flush() => container.pump();
  void groups(List<String> ids) => container
      .read(groupTimelineGroupSelectionNotifierProvider.notifier)
      .setLoadedGroups(
        memberId: 'self',
        groups: [
          for (final id in ids)
            GroupDto(id: id, ownerId: 'self', name: id, members: const []),
        ],
      );
  test('復元反映直後に所属が届いても端末設定を自動保存しない', () async {
    container.dispose();
    storage.value = CalendarGroupSettings(hasSavedSettings: false);
    final backup = _RestoringBackup();
    container = ProviderContainer(
      overrides: [
        calendarSettingsOwnerProvider.overrideWithValue('online:self'),
        calendarSettingsMemberIdProvider.overrideWithValue('self'),
        calendarGroupSettingsStorageProvider.overrideWithValue(storage),
        calendarWidgetGroupsChangedProvider.overrideWithValue(() async {}),
        offlineBackupNotifierProvider.overrideWith(() => backup),
      ],
    );
    container.listen(calendarGroupSettingsNotifierProvider, (_, _) {});
    await pumpEventQueue();
    container.read(offlineBackupNotifierProvider);
    backup.begin();
    groups(['restored']);
    await flush();
    expect(
      container
          .read(calendarGroupSettingsNotifierProvider)
          .effectiveSettings
          .visibleGroupIds,
      isEmpty,
    );
    expect(storage.value.hasSavedSettings, isFalse);
    container.dispose();
  });

  test('復元後の再読込は未保存でも復元された単独グループを自動選択しない', () async {
    await flush();
    storage.value = CalendarGroupSettings(hasSavedSettings: false);
    await container
        .read(calendarGroupSettingsNotifierProvider.notifier)
        .reload(afterRestore: true);
    groups(['restored']);
    await flush();
    final value = container.read(calendarGroupSettingsNotifierProvider);
    expect(value.effectiveSettings.visibleGroupIds, isEmpty);
    expect(value.effectiveSettings.defaultGroupId, isNull);
    expect(storage.value.hasSavedSettings, isFalse);
  });

  test('復元履歴が残る別Containerでは未保存の単独グループを初期選択しない', () async {
    container.dispose();
    storage.value = CalendarGroupSettings(hasSavedSettings: false);
    container = ProviderContainer(
      overrides: [
        calendarSettingsOwnerProvider.overrideWithValue('offline:restored'),
        calendarSettingsMemberIdProvider.overrideWithValue('self'),
        calendarGroupSettingsStorageProvider.overrideWithValue(storage),
        calendarWidgetGroupsChangedProvider.overrideWithValue(() async {}),
        calendarGroupInitializationAllowedProvider.overrideWithValue(
          (_) async => false,
        ),
      ],
    );
    container.listen(calendarGroupSettingsNotifierProvider, (_, _) {});
    groups(['only']);
    await flush();
    expect(
      container
          .read(calendarGroupSettingsNotifierProvider)
          .effectiveSettings
          .visibleGroupIds,
      isEmpty,
    );
    expect(storage.value.hasSavedSettings, isFalse);
  });

  test('復元中に利用者のProviderが再構築されても初期選択を復活させない', () async {
    await flush();
    storage.value = CalendarGroupSettings(hasSavedSettings: false);
    await container
        .read(calendarGroupSettingsNotifierProvider.notifier)
        .reload(afterRestore: true);
    container.updateOverrides([
      calendarWidgetGroupsChangedProvider.overrideWithValue(() async {
        widgetUpdates++;
      }),
      prepareCalendarWidgetRefreshProvider.overrideWithValue(setWidgetScope),
      calendarSettingsOwnerProvider.overrideWithValue('online:restored'),
      calendarSettingsMemberIdProvider.overrideWithValue('restored'),
      calendarGroupSettingsStorageProvider.overrideWithValue(storage),
    ]);
    await flush();
    container
        .read(groupTimelineGroupSelectionNotifierProvider.notifier)
        .setLoadedGroups(
          memberId: 'restored',
          groups: [
            const GroupDto(
              id: 'only',
              ownerId: 'restored',
              name: '復元データ',
              members: [],
            ),
          ],
        );
    await flush();
    expect(
      container
          .read(calendarGroupSettingsNotifierProvider)
          .effectiveSettings
          .visibleGroupIds,
      isEmpty,
    );
  });

  test('通知とは独立した所属変更を受信して表示対象を照合する', () async {
    final changes = StreamController<void>();
    addTearDown(changes.close);
    container.dispose();
    container = ProviderContainer(
      overrides: [
        calendarSettingsOwnerProvider.overrideWithValue('online:self'),
        calendarSettingsMemberIdProvider.overrideWithValue('self'),
        calendarGroupSettingsStorageProvider.overrideWithValue(storage),
        calendarWidgetGroupsChangedProvider.overrideWithValue(() async {
          widgetUpdates++;
        }),
        calendarMembershipChangesProvider.overrideWithValue(
          (_) => changes.stream,
        ),
        reloadCalendarMembershipsProvider.overrideWithValue((_) async => []),
      ],
    );
    container.listen(calendarGroupSettingsNotifierProvider, (_, _) {});
    await pumpEventQueue();
    groups(['a']);
    await flush();
    expect(
      container
          .read(calendarGroupSettingsNotifierProvider)
          .effectiveSettings
          .visibleGroupIds,
      {'a'},
    );
    changes.add(null);
    await pumpEventQueue();
    expect(
      container
          .read(calendarGroupSettingsNotifierProvider)
          .effectiveSettings
          .visibleGroupIds,
      isEmpty,
    );
    container.dispose();
  });

  test('起動時にウィジェットの表示対象が同じなら取得を開始しない', () async {
    widgetScope = '["online","online:self",["a"]]';
    groups(['a', 'b']);
    await pumpEventQueue();

    expect(
      container.read(calendarGroupSettingsNotifierProvider).canUseSettings,
      isTrue,
    );
    expect(widgetUpdates, 0);

    await container
        .read(calendarGroupSettingsNotifierProvider.notifier)
        .setVisibleGroups({'b'});
    await pumpEventQueue();

    expect(widgetScope, '["online","online:self",["b"]]');
    expect(widgetUpdates, 1);
  });

  var restrictions = 0;
  Future<_StartupCommonData> startWithUnconfirmedGroups() async {
    restrictions = 0;
    container.dispose();
    storage.value = CalendarGroupSettings(visibleGroupIds: {'a', 'b'});
    widgetScope = '["online","online:self",["a"]]';
    final common = _StartupCommonData();
    container = ProviderContainer(
      overrides: [
        calendarWidgetGroupsChangedProvider.overrideWithValue(() async {
          widgetUpdates++;
        }),
        prepareCalendarWidgetRefreshProvider.overrideWithValue(setWidgetScope),
        calendarSettingsOwnerProvider.overrideWithValue('online:self'),
        calendarSettingsMemberIdProvider.overrideWithValue('self'),
        calendarGroupSettingsStorageProvider.overrideWithValue(storage),
        startupCommonDataOwnerProvider.overrideWithValue('online:self'),
        restrictCalendarWidgetScopeProvider.overrideWithValue(() async {
          restrictions++;
        }),
        startupCommonDataNotifierProvider.overrideWith(() => common),
      ],
    );
    container.read(startupCommonDataNotifierProvider);
    container.listen(calendarGroupSettingsNotifierProvider, (_, _) {});
    groups(['a', 'b']);
    await pumpEventQueue();
    return common;
  }

  test('所属を再取得中でもトークンに合わせてウィジェットの表示範囲を絞る', () async {
    await startWithUnconfirmedGroups();
    final before = restrictions;
    groups(['b']);
    await pumpEventQueue();
    expect(restrictions, greaterThan(before));
  });
  test('起動時の未確認の所属でウィジェットの表示対象を上書きしない', () async {
    final common = await startWithUnconfirmedGroups();
    expect(
      container
          .read(calendarGroupSettingsNotifierProvider)
          .effectiveSettings
          .visibleGroupIds,
      {'a', 'b'},
    );
    expect(widgetScope, '["online","online:self",["a"]]');
    common.confirmGroups();
    groups(['a']);
    await pumpEventQueue();
    expect(widgetUpdates, 0);
  });

  test('所属の確認前でも利用者が表示グループを変更したら更新する', () async {
    await startWithUnconfirmedGroups();
    widgetScope = '["online","online:self",["a","b"]]';

    await container
        .read(calendarGroupSettingsNotifierProvider.notifier)
        .setVisibleGroups({'a'});
    await pumpEventQueue();

    expect(widgetScope, '["online","online:self",["a"]]');
    expect(widgetUpdates, 1);
  });

  test('起動中に非表示の所属グループだけが変わっても取得しない', () async {
    widgetScope = '["online","online:self",["a"]]';
    groups(['a', 'b']);
    await pumpEventQueue();

    groups(['a', 'c']);
    await pumpEventQueue();

    expect(widgetScope, '["online","online:self",["a"]]');
    expect(widgetUpdates, 0);
  });

  test('起動時に保存済みの表示対象から所属グループが外れたら更新する', () async {
    widgetScope = '["online","online:self",["a","removed"]]';
    groups(['a', 'b']);
    await pumpEventQueue();

    expect(widgetScope, '["online","online:self",["a"]]');
    expect(widgetUpdates, 1);
  });

  test('表示選択と有効な所属の変更でウィジェットを更新する', () async {
    groups(['a', 'b']);
    await flush();
    final before = widgetUpdates;
    await container
        .read(calendarGroupSettingsNotifierProvider.notifier)
        .setVisibleGroups({'b'});
    await flush();
    expect(widgetUpdates, greaterThan(before));
    final selected = widgetUpdates;
    groups(['a']);
    await flush();
    expect(widgetUpdates, greaterThan(selected));
  });

  for (final membershipsFirst in [true, false]) {
    test('保存設定がなく所属1件なら表示対象と既定グループを自動保存する（所属が先: $membershipsFirst）', () async {
      await flush();
      final initial = CalendarGroupSettings(hasSavedSettings: false);
      final pending = Completer<CalendarGroupSettings>();
      storage.pending = pending;
      final load = container
          .read(calendarGroupSettingsNotifierProvider.notifier)
          .reload();
      if (membershipsFirst) groups(['a']);
      pending.complete(initial);
      await load;
      if (!membershipsFirst) groups(['a']);
      await flush();
      final selected = container.read(calendarGroupSettingsNotifierProvider);
      expect(selected.effectiveSettings.visibleGroupIds, {'a'});
      expect(selected.effectiveSettings.defaultGroupId, 'a');
      expect(storage.value.hasSavedSettings, isTrue);
      expect(storage.value.visibleGroupIds, {'a'});
      storage.pending = null;
      await container
          .read(calendarGroupSettingsNotifierProvider.notifier)
          .setVisibleGroups({});
      expect(
        container
            .read(calendarGroupSettingsNotifierProvider)
            .effectiveSettings
            .defaultGroupId,
        'a',
      );
      await container
          .read(calendarGroupSettingsNotifierProvider.notifier)
          .setDefaultGroup(null);
      await container
          .read(calendarGroupSettingsNotifierProvider.notifier)
          .reload();
      expect(
        container
            .read(calendarGroupSettingsNotifierProvider)
            .effectiveSettings
            .visibleGroupIds,
        isEmpty,
      );
      expect(
        container
            .read(calendarGroupSettingsNotifierProvider)
            .effectiveSettings
            .defaultGroupId,
        isNull,
      );
    });
  }
  test('所属が複数または明示的な未選択設定がある場合は自動選択しない', () async {
    await flush();
    storage.value = CalendarGroupSettings(hasSavedSettings: false);
    groups(['a', 'b']);
    await container
        .read(calendarGroupSettingsNotifierProvider.notifier)
        .reload();
    expect(
      container
          .read(calendarGroupSettingsNotifierProvider)
          .effectiveSettings
          .visibleGroupIds,
      isEmpty,
    );
    storage.value = CalendarGroupSettings();
    await container
        .read(calendarGroupSettingsNotifierProvider.notifier)
        .reload();
    groups(['a']);
    await flush();
    expect(
      container
          .read(calendarGroupSettingsNotifierProvider)
          .effectiveSettings
          .visibleGroupIds,
      isEmpty,
    );
    expect(
      container
          .read(calendarGroupSettingsNotifierProvider)
          .effectiveSettings
          .defaultGroupId,
      isNull,
    );
  });
  test('初期選択の保存失敗では操作を待機し再取得から再試行できる', () async {
    await flush();
    storage.value = CalendarGroupSettings(hasSavedSettings: false);
    storage.failSave = true;
    groups(['a']);
    await container
        .read(calendarGroupSettingsNotifierProvider.notifier)
        .reload();
    expect(
      container.read(calendarGroupSettingsNotifierProvider).canUseSettings,
      isFalse,
    );
    expect(storage.value.visibleGroupIds, isEmpty);
    storage.failSave = false;
    await container
        .read(calendarGroupSettingsNotifierProvider.notifier)
        .reload();
    expect(
      container.read(calendarGroupSettingsNotifierProvider).canUseSettings,
      isTrue,
    );
    expect(
      container
          .read(calendarGroupSettingsNotifierProvider)
          .effectiveSettings
          .visibleGroupIds,
      {'a'},
    );
  });
  test('設定取得失敗では保存できず読み直してから操作を再開する', () async {
    storage.failLoad = true;
    await container
        .read(calendarGroupSettingsNotifierProvider.notifier)
        .reload();
    await flush();
    groups(['a', 'b']);
    expect(
      container.read(calendarGroupSettingsNotifierProvider).canUseSettings,
      isFalse,
    );
    expect(
      await container
          .read(calendarGroupSettingsNotifierProvider.notifier)
          .setVisibleGroups({'b'}),
      isFalse,
    );
    expect(storage.value.visibleGroupIds, {'a', 'removed'});
    storage.failLoad = false;
    await container
        .read(calendarGroupSettingsNotifierProvider.notifier)
        .reload();
    expect(
      container.read(calendarGroupSettingsNotifierProvider).canUseSettings,
      isTrue,
    );
  });
  test('設定の再取得が逆順で終わっても古い値へ戻さない', () async {
    await flush();
    final old = Completer<CalendarGroupSettings>();
    storage.pending = old;
    final first = container
        .read(calendarGroupSettingsNotifierProvider.notifier)
        .reload();
    storage.pending = null;
    storage.value = CalendarGroupSettings(visibleGroupIds: {'b'});
    await container
        .read(calendarGroupSettingsNotifierProvider.notifier)
        .reload();
    old.complete(CalendarGroupSettings(visibleGroupIds: {'old'}));
    await first;
    expect(
      container
          .read(calendarGroupSettingsNotifierProvider)
          .settings
          .visibleGroupIds,
      {'b'},
    );
  });
  test('所属取得成功時だけ対象を照合し既定値と表示を独立に更新する', () async {
    await flush();
    expect(
      container
          .read(calendarGroupSettingsNotifierProvider)
          .settings
          .visibleGroupIds,
      {'a', 'removed'},
    );
    groups(['a', 'b']);
    await flush();
    var state = container.read(calendarGroupSettingsNotifierProvider);
    expect(state.effectiveSettings.visibleGroupIds, {'a'});
    expect(state.effectiveSettings.defaultGroupId, 'b');
    expect(
      await container
          .read(calendarGroupSettingsNotifierProvider.notifier)
          .setDefaultGroup(null),
      isTrue,
    );
    state = container.read(calendarGroupSettingsNotifierProvider);
    expect(state.settings.visibleGroupIds, {'a', 'removed'});
    expect(state.settings.defaultGroupId, isNull);
  });
  test('保存失敗では確定済み設定を保持し再試行できる', () async {
    await flush();
    groups(['a', 'b']);
    storage.failSave = true;
    expect(
      await container
          .read(calendarGroupSettingsNotifierProvider.notifier)
          .setVisibleGroups({'b'}),
      isFalse,
    );
    expect(
      container
          .read(calendarGroupSettingsNotifierProvider)
          .settings
          .visibleGroupIds,
      {'a', 'removed'},
    );
    storage.failSave = false;
    expect(
      await container
          .read(calendarGroupSettingsNotifierProvider.notifier)
          .setVisibleGroups({'b'}),
      isTrue,
    );
    expect(
      container
          .read(calendarGroupSettingsNotifierProvider)
          .effectiveSettings
          .defaultGroupId,
      'b',
    );
  });
  test('利用者切替前の読み込み結果を反映しない', () async {
    final old = Completer<CalendarGroupSettings>();
    storage.pending = old;
    await flush();
    container.updateOverrides([
      calendarWidgetGroupsChangedProvider.overrideWithValue(() async {
        widgetUpdates++;
      }),
      prepareCalendarWidgetRefreshProvider.overrideWithValue(setWidgetScope),
      calendarSettingsOwnerProvider.overrideWithValue('online:other'),
      calendarSettingsMemberIdProvider.overrideWithValue('other'),
      calendarGroupSettingsStorageProvider.overrideWithValue(storage),
    ]);
    storage.pending = null;
    await flush();
    old.complete(CalendarGroupSettings(visibleGroupIds: {'old'}));
    await flush();
    expect(
      container
          .read(calendarGroupSettingsNotifierProvider)
          .settings
          .visibleGroupIds,
      isNot(contains('old')),
    );
  });
}
