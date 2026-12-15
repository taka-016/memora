import 'package:memora/application/dtos/account/user_dto.dart';
import 'package:memora/domain/entities/member/member.dart';
import 'package:memora/domain/repositories/member/member_repository.dart';
import 'package:memora/core/app_logger.dart';

class CreateMemberFromUserUseCase {
  final MemberRepository _memberRepository;

  CreateMemberFromUserUseCase(this._memberRepository);

  Future<bool> execute(UserDto user) async {
    final displayName = user.displayName?.trim();
    if (displayName == null ||
        displayName.isEmpty ||
        displayName.toLowerCase() == user.loginId.trim().toLowerCase()) {
      return false;
    }
    try {
      final newMember = Member(
        id: '',
        displayName: displayName,
        accountId: user.id,
        email: user.loginId,
      );

      await _memberRepository.saveMember(newMember);
      return true;
    } catch (e, stack) {
      logger.e(
        'CreateMemberFromUserUseCase.execute: ${e.toString()}',
        error: e,
        stackTrace: stack,
      );
      return false;
    }
  }
}
