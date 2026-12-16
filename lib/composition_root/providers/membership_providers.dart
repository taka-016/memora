import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:memora/application/services/membership_sync.dart';
import 'package:memora/infrastructure/services/firebase_membership.dart';

const membershipPendingMessage = '保存済みです。所属の反映待ちです。';

class MembershipPending implements Exception {
  const MembershipPending();
}

final membershipSyncProvider = Provider<MembershipSync?>((ref) => null);
final membershipChangesProvider = StreamProvider<String>(
  (ref) => const Stream.empty(),
);

final onlineMembershipOverrides = <Override>[
  membershipSyncProvider.overrideWith((ref) => firebaseMembershipSync()),
  membershipChangesProvider.overrideWith((ref) => membershipChanges()),
];
