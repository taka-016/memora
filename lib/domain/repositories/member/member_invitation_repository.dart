import 'package:memora/domain/entities/member/member_invitation.dart';

abstract class MemberInvitationRepository {
  Future<void> acceptInvitation(String accountId, MemberInvitation invitation);

  Future<void> saveMemberInvitation(MemberInvitation memberInvitation);
  Future<void> updateMemberInvitation(MemberInvitation memberInvitation);
  Future<void> deleteMemberInvitation(String id, {int? expectedVersion});
}
