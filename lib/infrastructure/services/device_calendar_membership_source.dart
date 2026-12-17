import 'package:memora/infrastructure/services/token_group_ids.dart';

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:memora/infrastructure/database/offline_database.dart';

class DeviceCalendarMembershipSource {
  const DeviceCalendarMembershipSource({
    this.watchIds = watchTokenGroupIds,
    this.firestore,
    this.database,
  });
  final Stream<Set<String>> Function(String) watchIds;
  final FirebaseFirestore? firestore;
  final OfflineDatabase? database;

  Stream<void> changes(String memberId) {
    final local = database;
    if (local != null) {
      return local
          .tableUpdates()
          .where(
            (updates) => updates.any(
              (update) => const {
                'groups',
                'group_members',
                'members',
              }.contains(update.table),
            ),
          )
          .map((_) {});
    }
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
