import 'package:memora/domain/repositories/member/member_invitation_repository.dart';

class CreateOrUpdateMemberInvitationUsecase {
  CreateOrUpdateMemberInvitationUsecase(this._repository);
  final MemberInvitationRepository _repository;
  Future<String> execute({
    required String inviteeId,
    required String inviterId,
  }) => _repository.issueInvitation(inviteeId);
}
