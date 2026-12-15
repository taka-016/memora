import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:memora/application/dtos/group/group_member_dto.dart';
import 'package:memora/domain/entities/group/group_member.dart';
import 'package:memora/infrastructure/mappers/firestore_mapper_value_parser.dart';
import 'package:memora/infrastructure/mappers/firestore_write_metadata.dart';

class FirestoreGroupMemberMapper {
  static GroupMemberDto? fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> groupMemberDoc,
  ) {
    final groupMemberData = groupMemberDoc.data() ?? {};
    final displayName = groupMemberData['displayName'] as String?;
    if (displayName == null) return null;
    return GroupMemberDto(
      textColor: groupMemberData['textColor'] as String?,
      color: groupMemberData['color'] as String? ?? '#2196F3',
      memberId: groupMemberData['memberId'] as String,
      groupId: groupMemberData['groupId'] as String? ?? '',
      isAdministrator: groupMemberData['isAdministrator'] as bool? ?? false,
      orderIndex: FirestoreMapperValueParser.asInt(
        groupMemberData['orderIndex'],
      ),
      displayName: displayName,
      birthday: FirestoreMapperValueParser.asDateTime(
        groupMemberData['birthday'],
      ),
      gender: groupMemberData['gender'] as String?,
    );
  }

  static Map<String, dynamic> toCreateFirestore(GroupMember groupMember) {
    return {
      'groupId': groupMember.groupId,
      'color': groupMember.color,
      'textColor': groupMember.textColor,
      'memberId': groupMember.memberId,
      'isAdministrator': groupMember.isAdministrator,
      'orderIndex': groupMember.orderIndex,
      ...FirestoreWriteMetadata.forCreate(),
    };
  }

  static Map<String, dynamic> toUpdateFirestore(GroupMember groupMember) =>
      toCreateFirestore(groupMember)..remove('createdAt');
}
