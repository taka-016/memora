import 'package:flutter/foundation.dart';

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
    ).registeredGroupIds(member.id);
    return (member.id, groups);
  },
);

Stream<Set<String>> membershipChanges() => FirebaseAuth.instance
    .idTokenChanges()
    .asyncMap((user) async {
      final claims = (await user?.getIdTokenResult())?.claims;
      return (
        user?.uid,
        claims?['memberId'],
        Set<String>.unmodifiable(
          (claims?['groupIds'] as List?)?.whereType<String>() ??
              const <String>[],
        ),
      );
    })
    .distinct((a, b) => a.$1 == b.$1 && a.$2 == b.$2 && setEquals(a.$3, b.$3))
    .skip(1)
    .map((value) => value.$3);
