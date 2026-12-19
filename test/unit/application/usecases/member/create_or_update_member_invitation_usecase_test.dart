import 'package:memora/domain/entities/member/member_invitation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memora/application/dtos/member/member_invitation_dto.dart';
import 'package:memora/application/queries/member/member_invitation_query_service.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:memora/application/usecases/member/create_or_update_member_invitation_usecase.dart';
import 'package:memora/domain/repositories/member/member_invitation_repository.dart';

import '../../../../helpers/test_exception.dart';
import 'create_or_update_member_invitation_usecase_test.mocks.dart';

final _uuidV7Pattern = RegExp(r'^[0-9a-f]{12}7[0-9a-f]{3}[89ab][0-9a-f]{15}$');

@GenerateMocks([MemberInvitationRepository, MemberInvitationQueryService])
void main() {
  late MockMemberInvitationRepository mockMemberInvitationRepository;
  late MockMemberInvitationQueryService mockMemberInvitationQueryService;
  late CreateOrUpdateMemberInvitationUsecase usecase;

  setUp(() {
    mockMemberInvitationRepository = MockMemberInvitationRepository();
    mockMemberInvitationQueryService = MockMemberInvitationQueryService();
    usecase = CreateOrUpdateMemberInvitationUsecase(
      mockMemberInvitationRepository,
      mockMemberInvitationQueryService,
    );
  });

  group('CreateOrUpdateMemberInvitationUsecase', () {
    test('既存の招待がない場合、UUID v7の招待コードで新規作成する', () async {
      // Arrange
      const inviteeId = 'invitee123';
      const inviterId = 'inviter456';

      when(mockMemberInvitationQueryService.getAllByInviteeId(inviteeId))
          .thenAnswer((_) async => []);

      // Act
      final invitationCode = await usecase.execute(
        inviteeId: inviteeId,
        inviterId: inviterId,
      );

      // Assert
      expect(invitationCode, matches(_uuidV7Pattern));

      // 新規作成処理が呼ばれることを確認
      verify(mockMemberInvitationRepository.saveMemberInvitation(any, any))
          .called(1);
    });

    test('再発行では同じ対象のすべての旧コードを置換する', () async {
      // Arrange
      const inviteeId = 'invitee123';
      const inviterId = 'inviter456';
      const existingInvitation = MemberInvitationDto(
        id: 'existing123',
        inviteeId: inviteeId,
        inviterId: 'old_inviter',
        invitationCode: 'old_code',
      );

      when(mockMemberInvitationQueryService.getAllByInviteeId(inviteeId))
          .thenAnswer(
            (_) async => [
              existingInvitation,
              existingInvitation.copyWith(id: 'another'),
            ],
          );

      // Act
      final invitationCode = await usecase.execute(
        inviteeId: inviteeId,
        inviterId: inviterId,
      );

      // Assert
      expect(invitationCode, isNotNull);
      expect(invitationCode, isNotEmpty);
      expect(invitationCode, isNot(equals('old_code'))); // 新しいコードが生成される

      // 更新処理が呼ばれることを確認
      final old =
          verify(
                mockMemberInvitationRepository.saveMemberInvitation(
                  any,
                  captureAny,
                ),
              ).captured.single
              as List<MemberInvitation>;
      expect(old.map((i) => i.id), ['existing123', 'another']);
    });

    test('招待情報の取得に失敗した場合は例外を呼び出し元へ伝播する', () async {
      const inviteeId = 'invitee123';
      const inviterId = 'inviter456';
      when(mockMemberInvitationQueryService.getAllByInviteeId(inviteeId))
          .thenThrow(TestException('招待情報取得失敗'));

      await expectLater(
        usecase.execute(inviteeId: inviteeId, inviterId: inviterId),
        throwsA(isA<TestException>()),
      );

      verifyNever(
        mockMemberInvitationRepository.saveMemberInvitation(any, any),
      );
    });
  });
}
