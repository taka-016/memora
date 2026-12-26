import 'dart:convert';

import 'package:memora/application/dtos/group/group_dto.dart';
import 'package:memora/application/dtos/member/member_dto.dart';
import 'package:memora/application/queries/group/group_query_service.dart';
import 'package:memora/application/services/calendar_group_settings_storage.dart';
import 'package:memora/application/usecases/member/get_current_member_usecase.dart';

class CalendarWidgetSelection {
  CalendarWidgetSelection({
    required this.ownerId,
    required List<GroupDto> visibleGroups,
  }) : visibleGroups = List.unmodifiable(visibleGroups);
  final String ownerId;
  final List<GroupDto> visibleGroups;
  String get cacheScope =>
      encodeScope(ownerId, visibleGroups.map((group) => group.id));

  static String encodeScope(
    String? ownerId,
    Iterable<String> visibleGroupIds,
  ) => jsonEncode(['online', ownerId, visibleGroupIds.toList()..sort()]);
}

class GetCalendarWidgetSelectionUsecase {
  const GetCalendarWidgetSelectionUsecase({
    required this.currentMember,
    required this.groups,
    required this.storage,
  });
  final GetCurrentMemberUseCase currentMember;
  final GroupQueryService groups;
  final CalendarGroupSettingsStorage storage;

  Future<CalendarWidgetSelection?> execute() async {
    final member = await currentMember.execute();
    if (member == null) return null;
    final ownerId = _ownerId(member);
    if (ownerId == null) return null;
    final memberships = await groups.getGroupsWithMembersByMemberId(member.id);
    final settings = await storage.load(ownerId);
    return CalendarWidgetSelection(
      ownerId: ownerId,
      visibleGroups: [
        for (final group in memberships)
          if (settings.visibleGroupIds.contains(group.id)) group,
      ],
    );
  }

  Future<String?> loadCurrentScope() async {
    final member = await currentMember.execute();
    if (member == null) return null;
    final ownerId = _ownerId(member);
    if (ownerId == null) return null;
    final groupIds = await groups.getGroupIdsByMemberId(member.id);
    final settings = await storage.load(ownerId);
    return CalendarWidgetSelection.encodeScope(
      ownerId,
      settings.visibleGroupIds.intersection(groupIds),
    );
  }

  String? _ownerId(MemberDto member) {
    final id = member.accountId;
    return id == null ? null : 'online:$id';
  }
}
