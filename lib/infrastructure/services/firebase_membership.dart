import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:memora/application/services/membership_sync.dart';
import 'package:memora/infrastructure/queries/group/firestore_group_query_service.dart';
import 'package:memora/infrastructure/services/firestore_account_member_source.dart';

MembershipSync firebaseMembershipSync() => MembershipSync(
  refresh: () async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return {};
    return (await user.getIdTokenResult(true)).claims ?? {};
  },
  registration: () async {
    final firestore = FirebaseFirestore.instance;
    final member = await FirestoreAccountMemberSource(firestore).current();
    if (member == null) throw StateError('本人の登録を確認できません');
    final groups = await FirestoreGroupQueryService(
      firestore: firestore,
      options: const GetOptions(source: Source.server),
    ).getGroupIdsByMemberId(member.id);
    return (member.id, groups);
  },
);

Stream<String> membershipChanges() => FirebaseAuth.instance
    .idTokenChanges()
    .asyncMap((user) async {
      final claims = (await user?.getIdTokenResult())?.claims;
      return jsonEncode([user?.uid, claims?['memberId'], claims?['groupIds']]);
    })
    .distinct()
    .skip(1);
