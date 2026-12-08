import 'package:flutter_test/flutter_test.dart';
import 'package:memora/application/dtos/member/member_event_dto.dart';
import 'package:memora/application/mappers/member/member_event_mapper.dart';
import 'package:memora/domain/entities/member/member_event.dart';

void main() {
  group('MemberEventMapper', () {
    test('MemberEventDtoからエンティティへ変換できる', () {
      const dto = MemberEventDto(
        groupId: 'g',
        id: 'member-event-003',
        memberId: 'member-010',
        year: 2026,
        memo: '入学式',
      );

      final entity = MemberEventMapper.toEntity(dto);

      expect(
        entity,
        const MemberEvent(
          groupId: 'g',
          id: 'member-event-003',
          memberId: 'member-010',
          year: 2026,
          memo: '入学式',
        ),
      );
    });

    test('MemberEventエンティティからDtoへ変換できる', () {
      const entity = MemberEvent(
        groupId: 'g',
        id: 'member-event-004',
        memberId: 'member-020',
        year: 2027,
        memo: '卒業式',
      );

      final dto = MemberEventMapper.toDto(entity);

      expect(
        dto,
        const MemberEventDto(
          groupId: 'g',
          id: 'member-event-004',
          memberId: 'member-020',
          year: 2027,
          memo: '卒業式',
        ),
      );
    });
  });
}
