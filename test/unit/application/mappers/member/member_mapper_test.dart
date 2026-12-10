import 'package:flutter_test/flutter_test.dart';
import 'package:memora/application/dtos/member/member_dto.dart';
import 'package:memora/application/mappers/member/member_mapper.dart';
import 'package:memora/domain/entities/member/member.dart';

void main() {
  group('MemberMapper', () {
    test('MemberエンティティをMemberDtoに正しく変換する', () {
      // Arrange
      final member = Member(
        id: 'member-1',
        accountId: 'account-1',
        ownerId: 'owner-1',
        hiraganaFirstName: 'たろう',
        hiraganaLastName: 'やまだ',
        kanjiFirstName: '太郎',
        kanjiLastName: '山田',
        firstName: 'Taro',
        lastName: 'Yamada',
        displayName: 'タロちゃん',
        type: 'family',
        birthday: DateTime(1990, 1, 1),
        gender: 'male',
        email: 'taro@example.com',
        phoneNumber: '09012345678',
      );

      // Act
      final dto = MemberMapper.toDto(member);

      // Assert
      expect(dto.id, 'member-1');
      expect(dto.accountId, 'account-1');
      expect(dto.ownerId, 'owner-1');
      expect(dto.hiraganaFirstName, 'たろう');
      expect(dto.hiraganaLastName, 'やまだ');
      expect(dto.kanjiFirstName, '太郎');
      expect(dto.kanjiLastName, '山田');
      expect(dto.firstName, 'Taro');
      expect(dto.lastName, 'Yamada');
      expect(dto.displayName, 'タロちゃん');
      expect(dto.type, 'family');
      expect(dto.birthday, DateTime(1990, 1, 1));
      expect(dto.gender, 'male');
      expect(dto.email, 'taro@example.com');
      expect(dto.phoneNumber, '09012345678');
    });

    test('オプショナルプロパティがnullのMemberエンティティをDtoに変換する', () {
      // Arrange
      final member = Member(id: 'member-2', displayName: 'ハナコ');

      // Act
      final dto = MemberMapper.toDto(member);

      // Assert
      expect(dto.id, 'member-2');
      expect(dto.accountId, isNull);
      expect(dto.ownerId, isNull);
      expect(dto.hiraganaFirstName, isNull);
      expect(dto.hiraganaLastName, isNull);
      expect(dto.kanjiFirstName, isNull);
      expect(dto.kanjiLastName, isNull);
      expect(dto.firstName, isNull);
      expect(dto.lastName, isNull);
      expect(dto.displayName, 'ハナコ');
      expect(dto.type, isNull);
      expect(dto.birthday, isNull);
      expect(dto.gender, isNull);
      expect(dto.email, isNull);
      expect(dto.phoneNumber, isNull);
    });

    test('MemberDtoをMemberエンティティに正しく変換する', () {
      // Arrange
      final dto = MemberDto(
        id: 'member-3',
        accountId: 'account-3',
        ownerId: 'owner-3',
        hiraganaFirstName: 'じろう',
        hiraganaLastName: 'さとう',
        kanjiFirstName: '次郎',
        kanjiLastName: '佐藤',
        firstName: 'Jiro',
        lastName: 'Sato',
        displayName: 'ジロー',
        type: 'friend',
        birthday: DateTime(1992, 2, 2),
        gender: 'male',
        email: 'jiro@example.com',
        phoneNumber: '08098765432',
      );

      // Act
      final entity = MemberMapper.toEntity(dto);

      // Assert
      expect(entity.id, 'member-3');
      expect(entity.accountId, 'account-3');
      expect(entity.ownerId, 'owner-3');
      expect(entity.hiraganaFirstName, 'じろう');
      expect(entity.hiraganaLastName, 'さとう');
      expect(entity.kanjiFirstName, '次郎');
      expect(entity.kanjiLastName, '佐藤');
      expect(entity.firstName, 'Jiro');
      expect(entity.lastName, 'Sato');
      expect(entity.displayName, 'ジロー');
      expect(entity.type, 'friend');
      expect(entity.birthday, DateTime(1992, 2, 2));
      expect(entity.gender, 'male');
      expect(entity.email, 'jiro@example.com');
      expect(entity.phoneNumber, '08098765432');
    });

    test('オプショナルプロパティがnullのDtoをエンティティに変換する', () {
      // Arrange
      final dto = MemberDto(id: 'member-4', displayName: 'ボブ');

      // Act
      final entity = MemberMapper.toEntity(dto);

      // Assert
      expect(entity.id, 'member-4');
      expect(entity.accountId, isNull);
      expect(entity.ownerId, isNull);
      expect(entity.hiraganaFirstName, isNull);
      expect(entity.hiraganaLastName, isNull);
      expect(entity.kanjiFirstName, isNull);
      expect(entity.kanjiLastName, isNull);
      expect(entity.firstName, isNull);
      expect(entity.lastName, isNull);
      expect(entity.displayName, 'ボブ');
      expect(entity.type, isNull);
      expect(entity.birthday, isNull);
      expect(entity.gender, isNull);
      expect(entity.email, isNull);
      expect(entity.phoneNumber, isNull);
    });
  });
}
