import 'package:memora/composition_root/providers/calendar_widget_providers.dart';
import 'package:memora/presentation/notifiers/startup/startup_common_data_notifier.dart';
import 'package:memora/composition_root/providers/startup_common_data_providers.dart';

import 'dart:convert';

import 'package:memora/presentation/notifiers/backup/offline_backup_notifier.dart';
import 'package:flutter/foundation.dart';
import 'package:memora/core/app_logger.dart';

import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:memora/application/models/calendar_group_settings.dart';
import 'package:memora/application/dtos/group/group_dto.dart';
import 'package:memora/composition_root/providers/calendar_group_settings_providers.dart';
import 'package:memora/presentation/notifiers/timeline/group_timeline_group_selection_notifier.dart';

part 'calendar_group_settings_notifier.g.dart';

class CalendarGroupSettingsState {
  CalendarGroupSettingsState({
    CalendarGroupSettings? settings,
    List<GroupDto> groups = const [],
    this.groupsReady = false,
    this.isLoading = true,
    this.isSaving = false,
    this.error = '',
    this.groupsError = '',
    this.loadFailed = false,
  }) : settings = settings ?? CalendarGroupSettings(),
       groups = List.unmodifiable(groups);
  final CalendarGroupSettings settings;
  final List<GroupDto> groups;
  final bool groupsReady;
  final bool isLoading;
  final bool isSaving;
  final String error;
  final String groupsError;
  final bool loadFailed;
  bool get canUseSettings =>
      groupsReady && !isLoading && !isSaving && !loadFailed;
  CalendarGroupSettings get effectiveSettings =>
      settings.retainGroups(groups.map((g) => g.id).toSet());
  Map<String, GroupDto> get _visibleGroups => {
    for (final group in groups)
      if (settings.visibleGroupIds.contains(group.id)) group.id: group,
  };
  CalendarGroupSettingsState copyWith({
    CalendarGroupSettings? settings,
    List<GroupDto>? groups,
    bool? groupsReady,
    bool? isLoading,
    bool? isSaving,
    String? error,
    String? groupsError,
    bool? loadFailed,
  }) => CalendarGroupSettingsState(
    settings: settings ?? this.settings,
    groups: groups ?? this.groups,
    groupsReady: groupsReady ?? this.groupsReady,
    isLoading: isLoading ?? this.isLoading,
    isSaving: isSaving ?? this.isSaving,
    error: error ?? this.error,
    groupsError: groupsError ?? this.groupsError,
    loadFailed: loadFailed ?? this.loadFailed,
  );
}

@Riverpod(keepAlive: true)
class CalendarGroupSettingsNotifier extends _$CalendarGroupSettingsNotifier {
  int _generation = 0;
  int _loadRequest = 0;
  String? _owner;
  bool _skipInitialSelection = false;
  @override
  CalendarGroupSettingsState build() {
    CalendarGroupSettingsState? lastUsable;
    listenSelf((_, next) {
      if (!next.canUseSettings) return;
      if (!_groupsConfirmed) {
        unawaited(_restrictWidgetScope());
        return;
      }
      final previous = lastUsable;
      lastUsable = next;
      final groupsChanged =
          previous != null &&
          !mapEquals(previous._visibleGroups, next._visibleGroups);
      if (previous != null &&
          !groupsChanged &&
          setEquals(
            previous.effectiveSettings.visibleGroupIds,
            next.effectiveSettings.visibleGroupIds,
          )) {
        return;
      }
      unawaited(_refreshWidget(groupsChanged: groupsChanged));
    });
    ref.listen(offlineBackupNotifierProvider, (_, next) {
      if (next.isRestoring) _skipInitialSelection = true;
    });
    final generation = ++_generation;
    _owner = ref.watch(calendarSettingsOwnerProvider);
    final memberId = ref.watch(calendarSettingsMemberIdProvider);
    final changes = ref.watch(calendarMembershipChangesProvider);
    if (_owner != null && memberId != null && changes != null) {
      var membershipRequest = 0;
      final subscription = changes(memberId).listen(
        (_) async {
          final request = ++membershipRequest;
          try {
            if (_usesCommonData) {
              await ref
                  .read(startupCommonDataNotifierProvider.notifier)
                  .refreshAfterChange();
              return;
            }
            final groups = await ref.read(reloadCalendarMembershipsProvider)(
              memberId,
            );
            if (!ref.mounted ||
                generation != _generation ||
                request != membershipRequest) {
              return;
            }
            ref
                .read(groupTimelineGroupSelectionNotifierProvider.notifier)
                .setLoadedGroups(memberId: memberId, groups: groups);
          } catch (error, stack) {
            if (ref.mounted && generation == _generation) {
              logger.w('所属変更後のグループ取得に失敗しました', error: error, stackTrace: stack);
            }
          }
        },
        onError: (Object error, StackTrace stack) {
          if (ref.mounted) {
            logger.w('グループの所属監視に失敗しました', error: error, stackTrace: stack);
          }
        },
      );
      ref.onDispose(() => unawaited(subscription.cancel()));
    }
    ref.onDispose(() => _generation++);
    void receive(GroupTimelineGroupSelectionState selection) {
      if (!ref.mounted ||
          generation != _generation ||
          selection.memberId != memberId) {
        return;
      }
      if (selection.status == GroupTimelineGroupSelectionStatus.loaded) {
        unawaited(
          _applyLoaded(
            state.copyWith(
              groups: selection.groups,
              groupsReady: true,
              groupsError: '',
            ),
          ),
        );
      } else if (selection.status == GroupTimelineGroupSelectionStatus.error) {
        state = state.copyWith(
          groupsReady: false,
          groupsError: selection.message,
        );
      } else {
        state = state.copyWith(groupsReady: false);
      }
    }

    ref.listen(
      groupTimelineGroupSelectionNotifierProvider,
      (_, next) => receive(next),
    );
    final selection = ref.read(groupTimelineGroupSelectionNotifierProvider);
    Future.microtask(() {
      if (!ref.mounted || generation != _generation) return;
      receive(selection);
      unawaited(reload());
    });
    return CalendarGroupSettingsState();
  }

  bool get _usesCommonData =>
      ref.read(startupCommonDataNotifierProvider.exists) &&
      ref.read(startupCommonDataOwnerProvider) != null;

  bool get _groupsConfirmed =>
      !_usesCommonData ||
      ref.read(startupCommonDataNotifierProvider).groupsConfirmed;

  Future<void> _restrictWidgetScope() async {
    try {
      await ref.read(restrictCalendarWidgetScopeProvider)();
    } catch (error, stack) {
      logger.w('ウィジェットの所属確認に失敗しました', error: error, stackTrace: stack);
    }
  }

  Future<void> _refreshWidget({bool groupsChanged = false}) async {
    try {
      final generation = _generation;
      final owner = _owner;
      final scope = owner == null
          ? null
          : jsonEncode([
              owner.split(':').first,
              owner,
              state.effectiveSettings.visibleGroupIds.toList()..sort(),
            ]);
      final needsRefresh = await ref.read(prepareCalendarWidgetRefreshProvider)(
        scope,
      );
      if (!ref.mounted || generation != _generation) return;
      if (needsRefresh || groupsChanged) {
        await ref.read(calendarWidgetGroupsChangedProvider)();
      }
    } catch (error, stack) {
      logger.w('表示設定変更後のウィジェット更新に失敗しました', error: error, stackTrace: stack);
    }
  }

  Future<void> reload({bool afterRestore = false}) async {
    if (afterRestore) _skipInitialSelection = true;
    final owner = _owner;
    if (owner == null || state.isSaving) return;
    final generation = _generation;
    final request = ++_loadRequest;
    state = state.copyWith(isLoading: true, error: '');
    try {
      final settings = await ref
          .read(calendarGroupSettingsStorageProvider)
          .load(owner);
      final allowed =
          !owner.startsWith('offline:') ||
          await ref.read(calendarGroupInitializationAllowedProvider)(owner);
      if (!ref.mounted ||
          generation != _generation ||
          request != _loadRequest) {
        return;
      }
      if (!allowed) _skipInitialSelection = true;
      await _applyLoaded(
        state.copyWith(settings: settings, isLoading: false, loadFailed: false),
      );
    } catch (_) {
      if (!ref.mounted ||
          generation != _generation ||
          request != _loadRequest) {
        return;
      }
      state = state.copyWith(
        isLoading: false,
        loadFailed: true,
        error: 'グループ設定を取得できませんでした。再試行してください',
      );
    }
  }

  Future<void> _applyLoaded(CalendarGroupSettingsState next) async {
    if (_skipInitialSelection ||
        !next.canUseSettings ||
        next.settings.hasSavedSettings ||
        next.groups.length != 1) {
      state = next;
      return;
    }
    final generation = _generation;
    final owner = _owner!;
    final id = next.groups.single.id;
    final settings = CalendarGroupSettings(
      visibleGroupIds: {id},
      defaultGroupId: id,
    );
    state = next.copyWith(isSaving: true);
    try {
      await ref
          .read(calendarGroupSettingsStorageProvider)
          .save(owner, settings);
      if (!ref.mounted || generation != _generation) return;
      state = state.copyWith(settings: settings, isSaving: false);
    } catch (_) {
      if (!ref.mounted || generation != _generation) return;
      state = state.copyWith(
        isSaving: false,
        loadFailed: true,
        error: 'グループ設定を保存できませんでした。再試行してください',
      );
    }
  }

  Future<bool> setVisibleGroups(Set<String> ids) => _save(
    CalendarGroupSettings(
      visibleGroupIds: ids,
      defaultGroupId: state.settings.defaultGroupId,
    ),
  );
  Future<bool> setDefaultGroup(String? id) => _save(
    CalendarGroupSettings(
      visibleGroupIds: state.settings.visibleGroupIds,
      defaultGroupId: id,
    ),
  );
  Future<bool> _save(CalendarGroupSettings settings) async {
    final owner = _owner;
    if (owner == null ||
        !state.canUseSettings ||
        state.isSaving ||
        !state.groupsReady) {
      return false;
    }
    final allowed = state.groups.map((g) => g.id).toSet();
    if (!allowed.containsAll(
          settings.visibleGroupIds.difference(state.settings.visibleGroupIds),
        ) ||
        (settings.defaultGroupId != null &&
            settings.defaultGroupId != state.settings.defaultGroupId &&
            !allowed.contains(settings.defaultGroupId))) {
      return false;
    }
    final generation = _generation;
    state = state.copyWith(isSaving: true, error: '');
    try {
      await ref
          .read(calendarGroupSettingsStorageProvider)
          .save(owner, settings);
      if (!ref.mounted || generation != _generation) return false;
      final previous = state.effectiveSettings.visibleGroupIds;
      state = state.copyWith(settings: settings, isSaving: false);
      if (!_groupsConfirmed &&
          !setEquals(previous, state.effectiveSettings.visibleGroupIds)) {
        unawaited(_refreshWidget());
      }
      return true;
    } catch (_) {
      if (ref.mounted && generation == _generation) {
        state = state.copyWith(
          isSaving: false,
          error: 'グループ設定を保存できませんでした。再試行してください',
        );
      }
      return false;
    }
  }
}
