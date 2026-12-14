import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:memora/application/dtos/group/group_dto.dart';
import 'package:memora/infrastructure/queries/calendar/firestore_calendar_group_watch_query_service.dart';

import '../../../../helpers/test_exception.dart';
import '../../repositories/group/firestore_group_repository_test.mocks.dart';

void main() {
  test('初回とメンバー変更は受信データを使い全員を再取得せず所属変更と解除を反映する', () async {
    final firestore = MockFirebaseFirestore();
    final groups = MockCollectionReference<Map<String, dynamic>>();
    final links = MockCollectionReference<Map<String, dynamic>>();
    final groupRef = MockDocumentReference<Map<String, dynamic>>();
    final groupDoc = MockDocumentSnapshot<Map<String, dynamic>>();
    final linkDoc = MockQueryDocumentSnapshot<Map<String, dynamic>>();
    final query = MockQuery<Map<String, dynamic>>();
    final snapshot = MockQuerySnapshot<Map<String, dynamic>>();
    var linkCancelled = false;
    var parentCancelled = false;
    final parentStream =
        StreamController<DocumentSnapshot<Map<String, dynamic>>>(
          onCancel: () {
            parentCancelled = true;
          },
        );
    final linkStream = StreamController<QuerySnapshot<Map<String, dynamic>>>(
      onCancel: () {
        linkCancelled = true;
      },
    );
    final groupData = <String, dynamic>{
      'name': '家族',
      'ownerId': 'm',
      'color': '#123456',
    };
    final linkData = <String, dynamic>{
      'groupId': 'g',
      'memberId': 'm',
      'displayName': '太郎',
      'color': '#FF0000',
    };
    when(firestore.collection('groups')).thenReturn(groups);
    when(firestore.collection('group_members')).thenReturn(links);
    when(groups.doc('g')).thenReturn(groupRef);
    when(groupRef.snapshots()).thenAnswer((_) => parentStream.stream);
    when(query.snapshots()).thenAnswer((_) => linkStream.stream);
    when(groupRef.get()).thenAnswer((_) async => groupDoc);
    when(groupDoc.exists).thenReturn(true);
    when(groupDoc.id).thenReturn('g');
    when(groupDoc.data()).thenAnswer((_) => groupData);
    when(linkDoc.data()).thenAnswer((_) => linkData);
    when(links.where('groupId', isEqualTo: 'g')).thenReturn(query);
    when(snapshot.docs).thenReturn([linkDoc]);
    final values = <GroupDto?>[];
    final errors = <Object>[];
    final subscription = FirestoreCalendarGroupWatchQueryService(firestore)
        .watchCalendarGroup('g')
        .listen(values.add, onError: errors.add);
    addTearDown(() async {
      await subscription.cancel();
      await parentStream.close();
      await linkStream.close();
    });
    Future<void> flush() => Future<void>(() {});
    parentStream.add(groupDoc);
    await flush();
    linkStream.add(snapshot);
    await flush();
    expect(values.last!.members.single.displayName, '太郎');
    verifyNever(groupRef.get());
    linkData['displayName'] = '花子';
    linkStream.add(snapshot);
    await flush();
    expect(values.last!.members.single.displayName, '花子');
    verifyNever(query.get());
    verifyNever(groupRef.get());
    linkData['textColor'] = '#000000';
    groupData['textColor'] = '#FFFFFF';
    linkData['color'] = '#00FF00';
    groupData['color'] = '#654321';
    linkStream.add(snapshot);
    parentStream.add(groupDoc);
    await flush();
    expect(values.last!.textColor, '#FFFFFF');
    expect(values.last!.members.single.textColor, '#000000');
    expect(values.last!.color, '#654321');
    expect(values.last!.members.single.color, '#00FF00');
    linkStream.addError(TestException('監視失敗'));
    await flush();
    expect(errors, hasLength(1));
    final beforeFailure = values.length;
    parentStream.add(groupDoc);
    await flush();
    expect(values, hasLength(beforeFailure));
    linkStream.add(snapshot);
    await flush();
    expect(values, hasLength(beforeFailure + 1));
    parentStream.addError(TestException('グループ監視失敗'));
    await flush();
    linkStream.add(snapshot);
    await flush();
    expect(errors, hasLength(2));
    expect(values, hasLength(beforeFailure + 1));
    parentStream.add(groupDoc);
    await flush();
    expect(values, hasLength(beforeFailure + 2));
    linkData.remove('displayName');
    linkStream.add(snapshot);
    await flush();
    expect(values.last!.members, isEmpty);
    verifyNever(firestore.collection('members'));
    when(snapshot.docs).thenReturn([]);
    linkStream.add(snapshot);
    await flush();
    expect(values.last!.members, isEmpty);
    await subscription.cancel();
    expect(linkCancelled, isTrue);
    expect(parentCancelled, isTrue);
  });
}
