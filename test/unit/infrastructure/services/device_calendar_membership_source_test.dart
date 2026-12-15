import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:memora/infrastructure/services/device_calendar_membership_source.dart';

import '../queries/calendar/firestore_calendar_watch_query_service_test.mocks.dart';

void main() {
  test('通知設定から独立して所属文書と所属グループの削除を監視する', () async {
    final firestore = MockFirebaseFirestore();
    final collection = MockCollectionReference();
    final query = MockQuery();
    final group = MockDocumentReference();
    final permissions =
        StreamController<QuerySnapshot<Map<String, dynamic>>>.broadcast();
    final tokens = StreamController<Set<String>>();
    addTearDown(tokens.close);
    final groups = StreamController<DocumentSnapshot<Map<String, dynamic>>>();
    addTearDown(permissions.close);
    addTearDown(groups.close);
    when(firestore.collection(any)).thenReturn(collection);
    when(collection.where('memberId', isEqualTo: 'm')).thenReturn(query);
    when(collection.doc('g')).thenReturn(group);
    when(
      query.where(
        'groupId',
        whereIn: ['g', 'other', 'retained', 'new', 'old', 'archived'],
      ),
    ).thenReturn(query);
    when(query.snapshots(includeMetadataChanges: true))
        .thenAnswer((_) => permissions.stream);
    when(group.snapshots()).thenAnswer((_) => groups.stream);
    final source = DeviceCalendarMembershipSource(
      claims: () => tokens.stream,
      firestore: firestore,
    );
    var updates = 0;
    final subscription = source.changes('m').listen((_) {
      updates++;
    });
    addTearDown(subscription.cancel);
    when(query.where('groupId', whereIn: ['other'])).thenReturn(query);
    tokens.add({'g', 'other', 'retained', 'new', 'old', 'archived'});
    await pumpEventQueue();
    final link = MockQueryDocumentSnapshot();
    when(link.data()).thenReturn({'groupId': 'g'});
    final membership = MockQuerySnapshot();
    when(membership.metadata).thenReturn(_Metadata(true));
    when(membership.docs).thenReturn([]);
    permissions.add(membership);
    await pumpEventQueue();
    expect(updates, 0);
    when(membership.metadata).thenReturn(_Metadata(false));
    when(membership.docs).thenReturn([link]);
    permissions.add(membership);
    await pumpEventQueue();
    final first = updates;
    groups.add(MockDocumentSnapshot());
    await pumpEventQueue();
    expect(updates, greaterThan(first));
    tokens.add({'other'});
    await pumpEventQueue();
    expect(groups.hasListener, isFalse);
    expect(updates, greaterThan(first + 1));
  });
}

class _Metadata implements SnapshotMetadata {
  _Metadata(this.isFromCache);
  @override
  final bool isFromCache;
  @override
  bool get hasPendingWrites => false;
}
