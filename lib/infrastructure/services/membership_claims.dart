import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

Future<Set<String>> currentGroupIds({bool force = false}) async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) throw StateError('ログインしてください');
  final token = await user.getIdTokenResult(force);
  if (FirebaseAuth.instance.currentUser?.uid != user.uid) {
    throw StateError('利用者が変わりました');
  }
  final ids = token.claims?['groupIds'] as List?;
  return ids?.cast<String>().toSet() ?? {};
}

Stream<Set<String>> membershipClaims() =>
    FirebaseAuth.instance.idTokenChanges().asyncMap((user) async {
      if (user == null) return <String>{};
      return currentGroupIds();
    });

Iterable<Query<Map<String, dynamic>>> membershipQueries(
  FirebaseFirestore firestore,
  String memberId,
  Set<String> ids,
) sync* {
  final list = ids.toList();
  for (var i = 0; i < list.length; i += 30) {
    yield firestore
        .collection('group_members')
        .where('memberId', isEqualTo: memberId)
        .where('groupId', whereIn: list.skip(i).take(30).toList());
  }
}

Stream<Set<String>> watchMemberships(
  FirebaseFirestore firestore,
  String memberId,
  Stream<Set<String>> claims,
) {
  late StreamController<Set<String>> output;
  StreamSubscription<Set<String>>? tokens;
  final subscriptions = <StreamSubscription<dynamic>>[];
  Set<String>? previous;
  var generation = 0;
  void replace(Set<String> ids) {
    final current = ++generation;
    for (final sub in subscriptions) {
      unawaited(sub.cancel());
    }
    subscriptions.clear();
    if (ids.isEmpty) {
      previous = {};
      output.add({});
      return;
    }
    final retained = previous?.intersection(ids);
    if (retained != null && retained.length != previous!.length) {
      previous = retained;
      output.add(retained);
    }
    final queries = membershipQueries(firestore, memberId, ids).toList();
    final results = <int, Set<String>>{};
    for (final (i, query) in queries.indexed) {
      subscriptions.add(
        query
            .snapshots(includeMetadataChanges: true)
            .listen(
              (snapshot) {
                if (current != generation) return;
                if (snapshot.metadata.isFromCache) return;
                results[i] = snapshot.docs
                    .map((doc) => doc.data()['groupId'] as String)
                    .where(ids.contains)
                    .toSet();
                if (results.length == queries.length) {
                  previous = results.values.expand((v) => v).toSet();
                  output.add(previous!);
                }
              },
              onError: (Object e, StackTrace stack) {
                if (current != generation) return;
                results.remove(i);
                output.addError(e, stack);
              },
            ),
      );
    }
  }

  output = StreamController(
    onListen: () {
      tokens = claims.listen(replace, onError: output.addError);
    },
    onCancel: () async {
      generation++;
      await tokens?.cancel();
      await Future.wait(subscriptions.map((s) => s.cancel()));
    },
  );
  return output.stream;
}
