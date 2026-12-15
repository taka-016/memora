import 'package:memora/application/usecases/member/membership_operation.dart';
import 'package:memora/domain/entities/group/group.dart';
import 'package:memora/domain/repositories/group/group_repository.dart';
import 'package:uuid/uuid.dart';

class FirestoreGroupRepository implements GroupRepository {
  FirestoreGroupRepository(this.save);
  final ManagementSave save;
  Map<String, dynamic> _changes(Group group) => {
    'name': group.name,
    'memo': group.memo,
    'color': group.color,
    'textColor': group.textColor,
    'members': [
      for (final member in group.members)
        {
          'memberId': member.memberId,
          'isAdministrator': member.isAdministrator,
          'color': member.color,
          'textColor': member.textColor,
        },
    ],
  };
  @override
  Future<String> saveGroup(Group group) async {
    final result = await save(
      'createGroup',
      const Uuid().v4(),
      _changes(group),
      null,
    );
    return result['targetId'] as String;
  }

  @override
  Future<void> updateGroup(Group group) async {
    await save('updateGroup', group.id, _changes(group), group.version);
  }

  @override
  Future<void> deleteGroup(String groupId, {int? expectedVersion}) async {
    await save('deleteGroup', groupId, {}, expectedVersion);
  }

  @override
  Future<void> deleteGroupMembersByMemberId(String memberId) =>
      throw UnsupportedError('オンラインでは所属だけを一括削除できません');
}
