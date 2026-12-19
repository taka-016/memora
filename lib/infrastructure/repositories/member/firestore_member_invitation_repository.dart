import 'package:memora/infrastructure/mappers/firestore_write_metadata.dart';
import 'package:memora/infrastructure/services/firestore_version_check.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:memora/domain/entities/member/member_invitation.dart';
import 'package:memora/domain/repositories/member/member_invitation_repository.dart';
import 'package:memora/infrastructure/mappers/member/firestore_member_invitation_mapper.dart';

class FirestoreMemberInvitationRepository
    implements MemberInvitationRepository {
  final FirebaseFirestore _firestore;

  FirestoreMemberInvitationRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Future<void> acceptInvitation(
    String accountId,
    MemberInvitation invitation,
  ) async {
    final registration = _firestore
        .collection('member_account_registrations')
        .doc(accountId);
    final target = _firestore.collection('members').doc(invitation.inviteeId);
    final code = _firestore
        .collection('member_invitations')
        .doc(invitation.invitationCode);
    await _firestore.runTransaction<void>((tx) async {
      final current = await tx.get(code);
      FirestoreVersionCheck.requireMatch(current.data(), invitation.version);
      tx.set(registration, {
        'memberId': target.id,
        'invitationCode': code.id,
        ...FirestoreWriteMetadata.forCreate(),
      });
      tx.update(target, {
        'accountId': accountId,
        'version': FieldValue.increment(1),
        ...FirestoreWriteMetadata.forUpdate(),
      });
      tx.delete(code);
    });
  }

  @override
  Future<void> saveMemberInvitation(
    MemberInvitation memberInvitation,
    List<MemberInvitation> previous,
  ) async {
    final invitations = _firestore.collection('member_invitations');
    final replacement = invitations.doc(memberInvitation.invitationCode);
    await _firestore.runTransaction<void>((tx) async {
      for (final old in previous) {
        final doc = await tx.get(invitations.doc(old.id));
        FirestoreVersionCheck.requireMatch(doc.data(), old.version);
      }
      FirestoreVersionCheck.requireAbsent((await tx.get(replacement)).data());
      for (final old in previous) {
        tx.delete(invitations.doc(old.id));
      }
      tx.set(
        replacement,
        FirestoreMemberInvitationMapper.toCreateFirestore(memberInvitation),
      );
    });
  }

  @override
  Future<void> deleteMemberInvitation(String id, {int? expectedVersion}) async {
    await FirestoreVersionCheck.delete(
      _firestore,
      _firestore.collection('member_invitations').doc(id),
      expectedVersion,
    );
  }
}
