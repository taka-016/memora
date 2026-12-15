import 'package:memora/infrastructure/services/firestore_account_member_source.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memora/infrastructure/queries/member/firestore_member_query_service.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'firestore_member_query_service_test.mocks.dart';

@GenerateMocks([
  FirestoreAccountMemberSource,
  FirebaseFirestore,
  CollectionReference,
  Query,
  QuerySnapshot,
  SnapshotMetadata,
  QueryDocumentSnapshot,
  DocumentReference,
  DocumentSnapshot,
])
void main() {
  group('FirestoreMemberQueryService', () {
    late MockFirebaseFirestore mockFirestore;
    late MockCollectionReference<Map<String, dynamic>> mockMembersCollection;
    late FirestoreMemberQueryService service;
    late MockFirestoreAccountMemberSource accountMember;

    setUp(() {
      mockFirestore = MockFirebaseFirestore();
      mockMembersCollection = MockCollectionReference<Map<String, dynamic>>();
      when(mockFirestore.collection('members'))
          .thenReturn(mockMembersCollection);
      accountMember = MockFirestoreAccountMemberSource();
      when(accountMember.forAccount(any)).thenAnswer(
        (call) =>
            FirestoreAccountMemberSource(mockFirestore)
                .forAccount(call.positionalArguments.single as String),
      );
      final self = MockQueryDocumentSnapshot<Map<String, dynamic>>();
      when(self.id).thenReturn('self');
      when(accountMember.current()).thenAnswer((_) async => self);
      service = FirestoreMemberQueryService(
        firestore: mockFirestore,
        accountMember: accountMember,
      );
    });

    test('管理対象と詳細は関数の結果から誕生日とバージョンを復元する', () async {
      final service = FirestoreMemberQueryService(
        firestore: mockFirestore,
        accountMember: accountMember,
        call: (name, data) async {
          final row = {
            'id': 'm',
            'birthday': 123,
            'version': 3,
            'displayName': '家族',
          };
          if (name == 'getManagedMembers') return [row];
          expect(name, 'getMemberDetail');
          expect(data['targetId'], 'm');
          return row;
        },
      );
      expect(
        (await service.getMembers()).single.birthday?.millisecondsSinceEpoch,
        123,
      );
      expect((await service.getMemberById('m'))?.version, 3);
    });
    test('アカウントIDに一致するメンバーを取得する', () async {
      final query = MockQuery<Map<String, dynamic>>();
      final snapshot = MockQuerySnapshot<Map<String, dynamic>>();
      final member = MockQueryDocumentSnapshot<Map<String, dynamic>>();
      when(mockMembersCollection.where('accountId', isEqualTo: 'account001'))
          .thenReturn(query);
      when(query.limit(1)).thenReturn(query);
      when(query.get()).thenAnswer((_) async => snapshot);
      when(snapshot.docs).thenReturn([member]);
      when(member.id).thenReturn('member001');
      when(member.data()).thenReturn({'displayName': '田中一郎'});
      final result = await service.getMemberByAccountId('account001');
      expect(result?.id, 'member001');
      expect(result?.displayName, '田中一郎');
      verifyNever(mockMembersCollection.doc(any));
    });

    for (final fromCache in [true, false]) {
      test('メンバーが0件ならサーバーの結果だけを未登録として扱う（キャッシュ=$fromCache）', () async {
        final query = MockQuery<Map<String, dynamic>>();
        final snapshot = MockQuerySnapshot<Map<String, dynamic>>();
        final metadata = MockSnapshotMetadata();
        when(mockMembersCollection.where('accountId', isEqualTo: 'missing'))
            .thenReturn(query);
        when(query.limit(1)).thenReturn(query);
        when(query.get()).thenAnswer((_) async => snapshot);
        when(snapshot.docs).thenReturn([]);
        when(snapshot.metadata).thenReturn(metadata);
        when(metadata.isFromCache).thenReturn(fromCache);

        final result = service.getMemberByAccountId('missing');
        if (fromCache) {
          await expectLater(result, throwsA(isA<FirebaseException>()));
        } else {
          expect(await result, isNull);
        }
      });
    }
  });
}
