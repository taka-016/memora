import 'package:firebase_auth/firebase_auth.dart';

Future<Set<String>> _ids(User? user, String memberId) async {
  final claims = (await user?.getIdTokenResult())?.claims;
  if (claims?['memberId'] != memberId) return {};
  return (claims?['groupIds'] as List?)?.whereType<String>().toSet() ?? {};
}

Future<Set<String>> tokenGroupIds(String memberId) =>
    _ids(FirebaseAuth.instance.currentUser, memberId);

Stream<Set<String>> watchTokenGroupIds(String memberId) => FirebaseAuth.instance
    .idTokenChanges()
    .asyncMap((user) => _ids(user, memberId));
