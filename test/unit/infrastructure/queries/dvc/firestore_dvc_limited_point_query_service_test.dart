import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memora/application/dtos/dvc/dvc_limited_point_dto.dart';
import 'package:memora/application/queries/order_by.dart';
import 'package:memora/infrastructure/queries/dvc/firestore_dvc_limited_point_query_service.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../../../../helpers/test_exception.dart';
import 'firestore_dvc_limited_point_query_service_test.mocks.dart';

@GenerateMocks([
  FirebaseFirestore,
  CollectionReference,
  Query,
  QuerySnapshot,
  QueryDocumentSnapshot,
])
void main() {
  group('FirestoreDvcLimitedPointQueryService', () {
    late MockFirebaseFirestore mockFirestore;
    late MockCollectionReference<Map<String, dynamic>> mockCollection;
    late FirestoreDvcLimitedPointQueryService service;

    setUp(() {
      mockFirestore = MockFirebaseFirestore();
      mockCollection = MockCollectionReference<Map<String, dynamic>>();
      when(mockFirestore.collection('dvc_limited_points'))
          .thenReturn(mockCollection);
      final contracts = MockCollectionReference<Map<String, dynamic>>();
      final query = MockQuery<Map<String, dynamic>>();
      final snapshot = MockQuerySnapshot<Map<String, dynamic>>();
      final doc = MockQueryDocumentSnapshot<Map<String, dynamic>>();
      when(mockFirestore.collection('dvc_point_contracts'))
          .thenReturn(contracts);
      when(contracts.where('groupId', isEqualTo: anyNamed('isEqualTo')))
          .thenReturn(query);
      when(query.get()).thenAnswer((_) async => snapshot);
      when(snapshot.docs).thenReturn([doc]);
      when(doc.id).thenReturn('c1');
      when(doc.data()).thenReturn({'groupId': 'g'});
      service = FirestoreDvcLimitedPointQueryService(firestore: mockFirestore);
    });

    test('契約を指定しない取得でも各契約IDへ問い合わせを限定する', () async {
      final query = MockQuery<Map<String, dynamic>>();
      final snapshot = MockQuerySnapshot<Map<String, dynamic>>();
      when(mockCollection.where('groupId', isEqualTo: 'g')).thenReturn(query);
      when(query.where('contractId', isEqualTo: 'c1')).thenReturn(query);
      when(query.get()).thenAnswer((_) async => snapshot);
      when(snapshot.docs).thenReturn([]);
      await service.getDvcLimitedPointsByGroupId('g');
      verify(query.where('contractId', isEqualTo: 'c1')).called(1);
    });

    test('契約IDで取得範囲を絞り込める', () async {
      final query = MockQuery<Map<String, dynamic>>();
      final snapshot = MockQuerySnapshot<Map<String, dynamic>>();
      when(mockCollection.where('groupId', isEqualTo: 'g1')).thenReturn(query);
      when(query.where('contractId', isEqualTo: 'c1')).thenReturn(query);
      when(query.get()).thenAnswer((_) async => snapshot);
      when(snapshot.docs).thenReturn([]);
      await service.getDvcLimitedPointsByGroupId('g1', contractId: 'c1');
      verify(query.where('contractId', isEqualTo: 'c1')).called(1);
    });

    test('groupIdで一覧を取得しorderByを適用できる', () async {
      const groupId = 'group001';
      final mockQuery = MockQuery<Map<String, dynamic>>();
      when(mockQuery.where('contractId', isEqualTo: 'c1'))
          .thenReturn(mockQuery);
      final mockSnapshot = MockQuerySnapshot<Map<String, dynamic>>();
      final mockDoc = MockQueryDocumentSnapshot<Map<String, dynamic>>();

      when(mockCollection.where('groupId', isEqualTo: groupId))
          .thenReturn(mockQuery);
      when(mockQuery.orderBy('startYearMonth', descending: false))
          .thenReturn(mockQuery);
      when(mockQuery.get()).thenAnswer((_) async => mockSnapshot);
      when(mockSnapshot.docs).thenReturn([mockDoc]);
      when(mockDoc.id).thenReturn('limited001');
      when(mockDoc.data()).thenReturn({
        'contractId': 'c1',
        'groupId': groupId,
        'startYearMonth': Timestamp.fromDate(DateTime(2025, 7)),
        'endYearMonth': Timestamp.fromDate(DateTime(2025, 12)),
        'point': 30,
        'memo': '追加分',
      });

      final result = await service.getDvcLimitedPointsByGroupId(
        groupId,
        orderBy: const [OrderBy('startYearMonth', descending: false)],
      );

      expect(result, hasLength(1));
      expect(result.first, isA<DvcLimitedPointDto>());
      expect(result.first.point, 30);
      verify(mockQuery.orderBy('startYearMonth', descending: false)).called(1);
    });

    test('例外時は取得失敗を伝える', () async {
      when(mockCollection.where('groupId', isEqualTo: anyNamed('isEqualTo')))
          .thenThrow(TestException('firestore error'));

      await expectLater(
        service.getDvcLimitedPointsByGroupId('group001'),
        throwsA(isA<TestException>()),
      );
    });
  });
}
