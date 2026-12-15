abstract class MemberInvitationRepository {
  Future<void> acceptInvitation(String invitationCode);
  Future<String> issueInvitation(String inviteeId);
}
