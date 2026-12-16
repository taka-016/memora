import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:memora/infrastructure/services/device_calendar_membership_source.dart';

import '../queries/calendar/firestore_calendar_watch_query_service_test.mocks.dart';

void main() {
  test('通知設定から独立してトークンの所属と所属グループの削除を監視する', () async {
    final firestore = MockFirebaseFirestore();
    final collection = MockCollectionReference();
    final group = MockDocumentReference();
    final permissions = StreamController<Set<String>>();
    final groups = StreamController<DocumentSnapshot<Map<String, dynamic>>>();
    addTearDown(permissions.close);
    addTearDown(groups.close);
    when(firestore.collection(any)).thenReturn(collection);
    when(collection.doc('g')).thenReturn(group);
    when(group.snapshots()).thenAnswer((_) => groups.stream);
    final source = DeviceCalendarMembershipSource(
      firestore: firestore,
      watchIds: (_) => permissions.stream,
    );
    var updates = 0;
    final subscription = source.changes('m').listen((_) {
      updates++;
    });
    addTearDown(subscription.cancel);
    permissions.add({'g'});
    await pumpEventQueue();
    final first = updates;
    groups.add(MockDocumentSnapshot());
    await pumpEventQueue();
    expect(updates, greaterThan(first));
    permissions.add({});
    await pumpEventQueue();
    expect(groups.hasListener, isFalse);
    expect(updates, greaterThan(first + 1));
  });
}
