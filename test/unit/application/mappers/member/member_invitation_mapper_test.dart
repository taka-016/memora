import 'package:flutter_test/flutter_test.dart';
import 'package:memora/application/dtos/member/member_invitation_dto.dart';
import 'package:memora/application/mappers/member/member_invitation_mapper.dart';
import 'package:memora/domain/entities/member/member_invitation.dart';

void main() {
  group('MemberInvitationMapper', () {
    test('MemberInvitationDtoからエンティティへ変換できる', () {
      final dto = MemberInvitationDto(
        id: 'invite-003',
        inviteeId: 'member-010',
        inviterId: 'member-020',
        invitationCode: 'CODE999',
      );

      final entity = MemberInvitationMapper.toEntity(dto);

      expect(
        entity,
        const MemberInvitation(
          id: 'invite-003',
          inviteeId: 'member-010',
          inviterId: 'member-020',
          invitationCode: 'CODE999',
        ),
      );
    });

    test('MemberInvitationエンティティからDtoへ変換できる', () {
      const entity = MemberInvitation(
        id: 'invite-004',
        inviteeId: 'member-030',
        inviterId: 'member-040',
        invitationCode: 'CODEABC',
      );

      final dto = MemberInvitationMapper.toDto(entity);

      expect(dto.id, 'invite-004');
      expect(dto.inviteeId, 'member-030');
      expect(dto.inviterId, 'member-040');
      expect(dto.invitationCode, 'CODEABC');
    });
  });
}
