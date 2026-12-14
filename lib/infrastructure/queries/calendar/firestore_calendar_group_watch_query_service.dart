import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:memora/application/dtos/group/group_dto.dart';
import 'package:memora/application/queries/calendar/calendar_group_watch_query_service.dart';
import 'package:memora/infrastructure/mappers/group/firestore_group_mapper.dart';
import 'package:memora/infrastructure/mappers/group/firestore_group_member_mapper.dart';

class FirestoreCalendarGroupWatchQueryService
    implements CalendarGroupWatchQueryService {
  FirestoreCalendarGroupWatchQueryService(this.firestore);
  final FirebaseFirestore firestore;

  @override
  Stream<GroupDto?> watchCalendarGroup(String groupId) {
    late StreamController<GroupDto?> controller;
    StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? parent;
    StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? memberships;
    DocumentSnapshot<Map<String, dynamic>>? group;
    QuerySnapshot<Map<String, dynamic>>? links;

    void publish() {
      final current = group;
      final snapshot = links;
      if (current == null || !current.exists || snapshot == null) return;
      controller.add(
        FirestoreGroupMapper.fromFirestore(
          current,
          members: [
            for (final doc in snapshot.docs)
              ?FirestoreGroupMemberMapper.fromFirestore(doc),
          ],
        ),
      );
    }

    controller = StreamController<GroupDto?>(
      onListen: () {
        parent = firestore
            .collection('groups')
            .doc(groupId)
            .snapshots()
            .listen(
              (doc) {
                group = doc;
                if (!doc.exists) {
                  controller.add(null);
                  unawaited(memberships?.cancel());
                  memberships = null;
                  links = null;
                  return;
                }
                memberships ??= firestore
                    .collection('group_members')
                    .where('groupId', isEqualTo: groupId)
                    .snapshots()
                    .listen(
                      (snapshot) {
                        links = snapshot;
                        publish();
                      },
                      onError: (Object error, StackTrace stack) {
                        links = null;
                        controller.addError(error, stack);
                      },
                    );
                publish();
              },
              onError: (Object error, StackTrace stack) {
                group = null;
                controller.addError(error, stack);
              },
            );
      },
      onCancel: () async {
        await parent?.cancel();
        await memberships?.cancel();
      },
    );
    return controller.stream;
  }
}
