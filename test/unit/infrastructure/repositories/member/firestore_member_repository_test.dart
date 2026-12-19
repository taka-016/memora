import '../../../../helpers/firestore_transaction_store.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:memora/infrastructure/repositories/member/firestore_member_repository.dart';
import 'package:memora/domain/entities/member/member.dart';

@GenerateMocks([
  FirebaseFirestore,
  CollectionReference,
  DocumentReference,
  QuerySnapshot,
  QueryDocumentSnapshot,
  DocumentSnapshot,
  Query,
])
import 'firestore_member_repository_test.mocks.dart';

void main() {
  group('FirestoreMemberRepository', () {
    late MockFirebaseFirestore mockFirestore;
    late MockCollectionReference<Map<String, dynamic>> mockCollection;
    late FirestoreMemberRepository repository;

    setUp(() {
      mockFirestore = MockFirebaseFirestore();
      mockCollection = MockCollectionReference<Map<String, dynamic>>();
      when(mockFirestore.collection('members')).thenReturn(mockCollection);
      repository = FirestoreMemberRepository(firestore: mockFirestore);
    });

    test('本人と未連携のメンバーを登録してもグループIDの一覧を保存しない', () async {
      final store = FirestoreTransactionStore();
      final repository = FirestoreMemberRepository(firestore: store.firestore);
      await repository.saveMember(
        const Member(id: '', accountId: 'uid', displayName: '本人'),
      );
      await repository.saveMember(
        const Member(id: '', ownerId: 'self', displayName: '家族'),
      );
      final members = store.rows.entries.where(
        (entry) => entry.key.startsWith('members/'),
      );
      expect(members, hasLength(2));
      expect(store.rows['member_account_registrations/uid'], {
        'memberId': 'generated-0',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      expect(store.rows, hasLength(3));
      for (final document in members.map((entry) => entry.value)) {
        expect(document['groupCount'], 0);
        expect(document.keys, isNot(contains('groupIds')));
        expect(document.keys, isNot(contains('managedGroupIds')));
      }
    });

    test('本人の削除ではメンバー文書を退避する', () async {
      final store = FirestoreTransactionStore();
      store.rows['members/m'] = {'version': 2, 'accountId': 'uid'};
      store.rows['member_account_registrations/uid'] = {};
      await FirestoreMemberRepository(firestore: store.firestore)
          .deleteMember('m', expectedVersion: 2);
      expect(store.rows, {
        'deleted_members/m': {'version': 2, 'accountId': 'uid'},
      });
      expect(store.commits, 1);
    });

    test('updateMemberがmembers collectionの該当ドキュメントを差分更新する', () async {
      final member = Member(
        id: 'member001',
        ownerId: 'admin001',
        displayName: '更新後表示名',
      );
      final mockDocRef = MockDocumentReference<Map<String, dynamic>>();

      when(mockCollection.doc('member001')).thenReturn(mockDocRef);
      when(mockDocRef.update(any)).thenAnswer((_) async {});

      await repository.updateMember(member);

      verify(mockCollection.doc('member001')).called(1);
      verify(
        mockDocRef.update(
          argThat(
            allOf([
              containsPair('ownerId', 'admin001'),
              containsPair('displayName', '更新後表示名'),
              contains('updatedAt'),
              predicate<Map<String, dynamic>>(
                (data) => !data.containsKey('createdAt'),
                'createdAtを含まない',
              ),
            ]),
          ),
        ),
      ).called(1);
    });
  });
}
