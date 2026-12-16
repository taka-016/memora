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
    StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? members;
    DocumentSnapshot<Map<String, dynamic>>? group;
    QuerySnapshot<Map<String, dynamic>>? links;
    void publish() {
      final current = group;
      final snapshot = links;
      if (current == null) return;
      if (!current.exists) {
        controller.add(null);
        return;
      }
      if (snapshot == null) return;
      controller.add(
        FirestoreGroupMapper.fromFirestore(
          current,
          members: [
            for (final link in snapshot.docs)
              if (link.data()['displayName'] is String)
                FirestoreGroupMemberMapper.fromFirestore(link),
          ],
        ),
      );
    }

    controller = StreamController<GroupDto?>(
      onListen: () {
        parent = firestore.collection('groups').doc(groupId).snapshots().listen(
          (doc) {
            group = doc;
            publish();
          },
          onError: controller.addError,
        );
        members = firestore
            .collection('group_members')
            .where('groupId', isEqualTo: groupId)
            .snapshots()
            .listen((docs) {
              links = docs;
              publish();
            }, onError: controller.addError);
      },
      onCancel: () async {
        await parent?.cancel();
        await members?.cancel();
      },
    );
    return controller.stream;
  }
}
