import 'package:flutter_test/flutter_test.dart';
import 'package:memora/application/dtos/group/group_event_dto.dart';
import 'package:memora/application/mappers/group/group_event_mapper.dart';
import 'package:memora/domain/entities/group/group_event.dart';

void main() {
  group('GroupEventMapper', () {
    test('GroupEventDtoからエンティティへ変換できる', () {
      const dto = GroupEventDto(
        id: 'event-003',
        groupId: 'group-003',
        year: 2024,
        memo: '定例会議',
      );

      final entity = GroupEventMapper.toEntity(dto);

      expect(
        entity,
        const GroupEvent(
          id: 'event-003',
          groupId: 'group-003',
          year: 2024,
          memo: '定例会議',
        ),
      );
    });

    test('GroupEventエンティティからDtoへ変換できる', () {
      const entity = GroupEvent(
        id: 'event-004',
        groupId: 'group-004',
        year: 2025,
        memo: '打ち上げ',
      );

      final dto = GroupEventMapper.toDto(entity);

      expect(
        dto,
        const GroupEventDto(
          id: 'event-004',
          groupId: 'group-004',
          year: 2025,
          memo: '打ち上げ',
        ),
      );
    });
  });
}
