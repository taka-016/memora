import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:memora/application/dtos/group/group_member_dto.dart';
import 'package:memora/domain/entities/group/group_member.dart';
import 'package:memora/infrastructure/mappers/firestore_mapper_value_parser.dart';
import 'package:memora/infrastructure/mappers/firestore_write_metadata.dart';

class FirestoreGroupMemberMapper {
  static GroupMemberDto fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> groupMemberDoc,
    DocumentSnapshot<Map<String, dynamic>> memberDoc,
  ) {
    final groupMemberData = groupMemberDoc.data() ?? {};
    final memberData = memberDoc.data() ?? {};
    return GroupMemberDto(
      textColor: groupMemberData['textColor'] as String?,
      color: groupMemberData['color'] as String? ?? '#2196F3',
      memberId: memberDoc.id,
      groupId: groupMemberData['groupId'] as String? ?? '',
      isAdministrator: groupMemberData['isAdministrator'] as bool? ?? false,
      orderIndex: FirestoreMapperValueParser.asInt(
        groupMemberData['orderIndex'],
      ),
      accountId: memberData['accountId'] as String?,
      ownerId: memberData['ownerId'] as String?,
      hiraganaFirstName: memberData['hiraganaFirstName'] as String?,
      hiraganaLastName: memberData['hiraganaLastName'] as String?,
      kanjiFirstName: memberData['kanjiFirstName'] as String?,
      kanjiLastName: memberData['kanjiLastName'] as String?,
      firstName: memberData['firstName'] as String?,
      lastName: memberData['lastName'] as String?,
      displayName: memberData['displayName'] as String? ?? '',
      type: memberData['type'] as String?,
      birthday: FirestoreMapperValueParser.asDateTime(memberData['birthday']),
      gender: memberData['gender'] as String?,
      email: memberData['email'] as String?,
      phoneNumber: memberData['phoneNumber'] as String?,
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
