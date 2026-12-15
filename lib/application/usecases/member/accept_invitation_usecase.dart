import 'package:memora/application/usecases/member/membership_operation.dart';
import 'package:memora/domain/repositories/member/member_invitation_repository.dart';

class AcceptInvitationUseCase {
  AcceptInvitationUseCase(this._repository);
  final MemberInvitationRepository _repository;
  Future<bool> execute(String invitationCode, String userId) async {
    try {
      await _repository.acceptInvitation(invitationCode);
      return true;
    } on MembershipDeferred {
      rethrow;
    } catch (_) {
      return false;
    }
  }
}
