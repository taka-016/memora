import 'package:memora/infrastructure/services/token_group_ids.dart';

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

class DeviceCalendarMembershipSource {
  const DeviceCalendarMembershipSource({
    this.watchIds = watchTokenGroupIds,
    this.firestore,
  });
  final Stream<Set<String>> Function(String) watchIds;
  final FirebaseFirestore? firestore;

  Stream<void> changes(String memberId) {
    late StreamController<void> controller;
    StreamSubscription<Set<String>>? memberships;
    final subscriptions =
        <String, StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>>{};
    var closed = false;
    void update(Set<String> ids) {
      if (closed) return;
      for (final id in subscriptions.keys.toList()) {
        if (!ids.contains(id)) unawaited(subscriptions.remove(id)!.cancel());
      }
      for (final id in ids) {
        if (subscriptions.containsKey(id)) continue;
        subscriptions[id] = firestore!
            .collection('groups')
            .doc(id)
            .snapshots()
            .listen((_) {
              if (!closed && subscriptions.containsKey(id)) {
                controller.add(null);
              }
            }, onError: controller.addError);
      }
      controller.add(null);
    }

    controller = StreamController<void>(
      onListen: () {
        memberships = watchIds(memberId)
            .listen(update, onError: controller.addError);
      },
      onCancel: () async {
        closed = true;
        await memberships?.cancel();
        for (final sub in subscriptions.values) {
          await sub.cancel();
        }
      },
    );
    return controller.stream;
  }
}
