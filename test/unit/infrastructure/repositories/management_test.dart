import 'package:flutter_test/flutter_test.dart';
import 'package:memora/domain/entities/group/group.dart';
import 'package:memora/domain/entities/group/group_member.dart';
import 'package:memora/domain/entities/member/member.dart';
import 'package:memora/infrastructure/repositories/group/firestore_group_repository.dart';
import 'package:memora/infrastructure/repositories/member/firestore_member_repository.dart';
import 'package:memora/infrastructure/repositories/member/firestore_member_invitation_repository.dart';

void main() {
  test('グループ編集と削除は期待バージョンを渡し、所属には個人情報を含めない', () async {
    final names = <String>[];
    final repo = FirestoreGroupRepository((name, id, changes, version) async {
      names.add(name);
      expect(id, 'g');
      expect(version, 3);
      if (name == 'updateGroup') {
        expect(changes['members'], [
          {
            'memberId': 'm',
            'color': '#2196F3',
            'textColor': null,
            'isAdministrator': true,
          },
        ]);
      }
      return {};
    });
    await repo.updateGroup(
      Group(
        id: 'g',
        version: 3,
        ownerId: 'm',
        name: '家族',
        members: const [
          GroupMember(groupId: 'g', memberId: 'm', isAdministrator: true),
        ],
      ),
    );
    await repo.deleteGroup('g', expectedVersion: 3);
    expect(names, ['updateGroup', 'deleteGroup']);
  });
  test('本人登録と管理メンバーを区別し、招待は関数の発行したコードで受理する', () async {
    final names = <String>[];
    Future<Map<String, dynamic>> save(
      String name,
      String id,
      Map<String, dynamic> changes,
      int? version,
    ) async {
      names.add(name);
      expect(changes.containsKey('accountId'), isFalse);
      if (name == 'acceptInvitation') expect(changes['invitationCode'], 'code');
      return {'invitationCode': 'code'};
    }

    final members = FirestoreMemberRepository(save);
    await members.saveMember(
      const Member(id: '', accountId: 'uid', displayName: '本人'),
    );
    await members.saveMember(
      const Member(id: '', ownerId: 'm', displayName: '家族'),
    );
    final invitations = FirestoreMemberInvitationRepository(save);
    await invitations.acceptInvitation(await invitations.issueInvitation('n'));
    expect(names, [
      'registerMember',
      'saveMember',
      'issueInvitation',
      'acceptInvitation',
    ]);
  });
}
