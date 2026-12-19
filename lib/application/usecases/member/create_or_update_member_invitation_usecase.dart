import 'package:memora/application/mappers/member/member_invitation_mapper.dart';
import 'package:memora/application/queries/member/member_invitation_query_service.dart';
import 'package:uuid/uuid.dart';
import 'package:memora/domain/entities/member/member_invitation.dart';
import 'package:memora/domain/repositories/member/member_invitation_repository.dart';

class CreateOrUpdateMemberInvitationUsecase {
  final MemberInvitationRepository _memberInvitationRepository;
  final MemberInvitationQueryService _memberInvitationQueryService;

  CreateOrUpdateMemberInvitationUsecase(
    this._memberInvitationRepository,
    this._memberInvitationQueryService,
  );

  Future<String> execute({
    required String inviteeId,
    required String inviterId,
  }) async {
    final existing = await _memberInvitationQueryService.getAllByInviteeId(
      inviteeId,
    );
    final invitationCode = const Uuid().v7().replaceAll('-', '');
    await _memberInvitationRepository.saveMemberInvitation(
      MemberInvitation(
        id: '',
        inviteeId: inviteeId,
        inviterId: inviterId,
        invitationCode: invitationCode,
      ),
      MemberInvitationMapper.toEntityList(existing),
    );
    return invitationCode;
  }
}
