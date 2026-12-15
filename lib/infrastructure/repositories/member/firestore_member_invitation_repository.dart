import 'package:memora/application/usecases/member/membership_operation.dart';
import 'package:memora/domain/repositories/member/member_invitation_repository.dart';

class FirestoreMemberInvitationRepository
    implements MemberInvitationRepository {
  FirestoreMemberInvitationRepository(this.save);
  final ManagementSave save;
  @override
  Future<void> acceptInvitation(String invitationCode) async {
    await save('acceptInvitation', 'invitation', {
      'invitationCode': invitationCode,
    }, null);
  }

  @override
  Future<String> issueInvitation(String inviteeId) async {
    final result = await save('issueInvitation', inviteeId, {}, null);
    return result['invitationCode'] as String;
  }
}
