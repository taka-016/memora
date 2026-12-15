import 'package:memora/application/usecases/member/membership_operation.dart';
import 'package:memora/domain/entities/member/member.dart';
import 'package:memora/domain/repositories/member/member_repository.dart';
import 'package:uuid/uuid.dart';

class FirestoreMemberRepository implements MemberRepository {
  FirestoreMemberRepository(this.save);
  final ManagementSave save;
  Map<String, dynamic> _changes(Member member) => {
    'displayName': member.displayName,
    'email': member.email,
    'phoneNumber': member.phoneNumber,
    'birthday': member.birthday?.millisecondsSinceEpoch,
    'gender': member.gender,
    'type': member.type,
    'hiraganaFirstName': member.hiraganaFirstName,
    'hiraganaLastName': member.hiraganaLastName,
    'kanjiFirstName': member.kanjiFirstName,
    'kanjiLastName': member.kanjiLastName,
    'firstName': member.firstName,
    'lastName': member.lastName,
  };
  @override
  Future<void> saveMember(Member member) async {
    await save(
      member.accountId != null && member.ownerId == null
          ? 'registerMember'
          : 'saveMember',
      const Uuid().v4(),
      _changes(member),
      null,
    );
  }

  @override
  Future<void> updateMember(Member member) async {
    if (member.version == null) throw const SaveRejected('更新前のバージョンが必要です');
    await save('saveMember', member.id, _changes(member), member.version);
  }

  @override
  Future<void> deleteMember(String memberId, {int? expectedVersion}) async {
    await save('deleteMember', memberId, {}, expectedVersion);
  }
}
