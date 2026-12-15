import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:memora/application/usecases/member/membership_operation.dart';
import 'package:memora/infrastructure/services/membership_claims.dart';
import 'package:uuid/uuid.dart';

Future<dynamic> callManagement(String name, Map<String, dynamic> data) async {
  try {
    final functions = FirebaseFunctions.instanceFor(region: 'asia-northeast1');
    return (await functions.httpsCallable(name).call(data)).data;
  } on FirebaseFunctionsException catch (e) {
    if (name == 'getMembershipOperation' && e.code == 'not-found') {
      throw const OperationMissing();
    }
    if (const {
      'invalid-argument',
      'permission-denied',
      'unauthenticated',
      'already-exists',
      'aborted',
      'resource-exhausted',
      'failed-precondition',
      'not-found',
    }.contains(e.code)) {
      throw SaveRejected(e.message ?? '保存できませんでした');
    }
    rethrow;
  }
}

MembershipOperation managementOperation(
  String name,
  String id,
  Map<String, dynamic> changes,
  int? version,
  Future<void> Function() ensureAvailable,
) {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  void checkUser() {
    if (uid == null || FirebaseAuth.instance.currentUser?.uid != uid) {
      throw const SaveRejected('利用者が変わりました');
    }
  }

  var sent = false;
  return MembershipOperation(
    name,
    {
      'operationId': const Uuid().v4(),
      'targetId': id,
      'changes': changes,
      'expectedVersion': ?version,
    },
    uid: uid,
    call: (method, data) async {
      if (method == name) {
        if (sent) await ensureAvailable();
        sent = true;
      }
      checkUser();
      return callManagement(method, data);
    },
    refresh: () async {
      checkUser();
      return currentGroupIds(force: true);
    },
  );
}
