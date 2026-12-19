import 'package:flutter_test/flutter_test.dart';
import 'package:memora/application/dtos/member/member_invitation_dto.dart';
import 'package:memora/application/queries/member/member_invitation_query_service.dart';
import 'package:memora/application/usecases/member/accept_invitation_usecase.dart';
import 'package:memora/domain/entities/member/member_invitation.dart';
import 'package:memora/domain/repositories/member/member_invitation_repository.dart';
import 'package:memora/infrastructure/time/fixed_app_clock.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../../../../helpers/test_exception.dart';
import 'accept_invitation_usecase_test.mocks.dart';

@GenerateMocks([MemberInvitationQueryService, MemberInvitationRepository])
void main() {
  late MockMemberInvitationQueryService query;
  late MockMemberInvitationRepository repository;
  late AcceptInvitationUseCase usecase;
  final now = DateTime.utc(2026, 10, 18, 12);
  const invitation = MemberInvitationDto(
    id: 'i',
    inviteeId: 'm',
    inviterId: 'owner',
    invitationCode: 'code',
    version: 2,
  );
  const other = MemberInvitationDto(
    id: 'j',
    inviteeId: 'm',
    inviterId: 'owner',
    invitationCode: 'other',
    version: 4,
  );
  setUp(() {
    query = MockMemberInvitationQueryService();
    repository = MockMemberInvitationRepository();
    usecase = AcceptInvitationUseCase(query, repository, FixedAppClock(now));
    when(query.getByInvitationCode('code')).thenAnswer((_) async => invitation);
    when(query.getByInvitationCode('other')).thenAnswer((_) async => other);
  });
  for (final code in ['code', 'other']) {
    test('入力した招待だけで受理する $code', () async {
      expect(await usecase.execute(code, 'user'), isTrue);
      final invitation =
          verify(repository.acceptInvitation('user', captureAny))
                  .captured
                  .single
              as MemberInvitation;
      expect(invitation.invitationCode, code);
      expect(invitation.inviteeId, 'm');
      verifyNever(query.getAllByInviteeId(any));
    });
  }
  test('コードが存在しない場合は承認しない', () async {
    when(query.getByInvitationCode('code')).thenAnswer((_) async => null);
    expect(await usecase.execute('code', 'user'), isFalse);
    verifyNever(repository.acceptInvitation(any, any));
  });
  for (final reissued in [false, true]) {
    for (final age in [
      const Duration(hours: 24),
      const Duration(hours: 24, seconds: 1),
    ]) {
      test('有効期限は${reissued ? '再発行' : '発行'}から$ageで判定する', () async {
        final issued = now.subtract(age);
        final value = invitation.copyWith(
          createdAt: reissued
              ? issued.subtract(const Duration(days: 2))
              : issued,
          updatedAt: reissued ? issued : null,
        );
        when(query.getByInvitationCode('code')).thenAnswer((_) async => value);
        expect(
          await usecase.execute('code', 'user'),
          age == const Duration(hours: 24),
        );
      });
    }
  }
  for (final failAt in ['取得', '保存']) {
    test('$failAtの失敗を承認成功にしない', () async {
      if (failAt == '取得') {
        when(query.getByInvitationCode('code')).thenThrow(TestException());
      } else {
        when(repository.acceptInvitation(any, any)).thenThrow(TestException());
      }
      expect(await usecase.execute('code', 'user'), isFalse);
    });
  }
}
