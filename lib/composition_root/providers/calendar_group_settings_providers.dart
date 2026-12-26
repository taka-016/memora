import 'package:memora/infrastructure/services/home_widget_calendar_cache_storage.dart';

import 'dart:io';

import 'package:memora/application/dtos/group/group_dto.dart';
import 'package:memora/infrastructure/services/device_calendar_membership_source.dart';
import 'package:memora/composition_root/factories/query_service_factory.dart';
import 'package:memora/composition_root/providers/calendar_widget_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memora/application/services/calendar_group_settings_storage.dart';
import 'package:memora/infrastructure/services/shared_preferences_calendar_group_settings_storage.dart';
import 'package:memora/presentation/notifiers/auth/auth_notifier.dart';
import 'package:memora/presentation/notifiers/member/current_member_notifier.dart';

final calendarGroupSettingsStorageProvider =
    Provider<CalendarGroupSettingsStorage>(
      (ref) => const SharedPreferencesCalendarGroupSettingsStorage(),
    );
final calendarSettingsMemberIdProvider = Provider<String?>(
  (ref) => ref.watch(currentMemberNotifierProvider).member?.id,
);
final calendarSettingsOwnerProvider = Provider<String?>((ref) {
  final id = ref.watch(authNotifierProvider).user?.id;
  return id == null ? null : 'online:$id';
});

final calendarWidgetGroupsChangedProvider = Provider<Future<void> Function()>(
  (ref) =>
      () => ref.read(refreshCalendarWidgetProvider)(null),
);

final calendarMembershipChangesProvider =
    Provider<Stream<void> Function(String)?>((ref) {
      if (!Platform.isAndroid) return null;
      return DeviceCalendarMembershipSource(
        firestore: ref.watch(firebaseFirestoreProvider),
      ).changes;
    });
final reloadCalendarMembershipsProvider =
    Provider<Future<List<GroupDto>> Function(String)>(
      (ref) =>
          (memberId) => ref
              .read(groupQueryServiceProvider)
              .getGroupsWithMembersByMemberId(memberId),
    );

final prepareCalendarWidgetRefreshProvider =
    Provider<Future<bool> Function(String?)>(
      (ref) => (scope) async {
        if (!Platform.isAndroid) return false;
        return const HomeWidgetCalendarCacheStorage().setScope(scope);
      },
    );
