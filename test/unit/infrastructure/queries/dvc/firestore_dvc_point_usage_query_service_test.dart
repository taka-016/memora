import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memora/application/dtos/dvc/dvc_point_usage_dto.dart';
import 'package:memora/application/queries/order_by.dart';
import 'package:memora/infrastructure/queries/dvc/firestore_dvc_point_usage_query_service.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../../../../helpers/test_exception.dart';
import 'firestore_dvc_point_usage_query_service_test.mocks.dart';

@GenerateMocks([
  FirebaseFirestore,
  CollectionReference,
  Query,
  QuerySnapshot,
  QueryDocumentSnapshot,
])
void main() {
  group('FirestoreDvcPointUsageQueryService', () {
    late MockFirebaseFirestore mockFirestore;
    late MockCollectionReference<Map<String, dynamic>> mockCollection;
    late FirestoreDvcPointUsageQueryService service;

    setUp(() {
      mockFirestore = MockFirebaseFirestore();
      mockCollection = MockCollectionReference<Map<String, dynamic>>();
      when(mockFirestore.collection('dvc_point_usages'))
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
      service = FirestoreDvcPointUsageQueryService(firestore: mockFirestore);
    });

    test('契約を指定しない取得でも各契約IDへ問い合わせを限定する', () async {
      final query = MockQuery<Map<String, dynamic>>();
      final snapshot = MockQuerySnapshot<Map<String, dynamic>>();
      when(mockCollection.where('groupId', isEqualTo: 'g')).thenReturn(query);
      when(query.where('contractId', isEqualTo: 'c1')).thenReturn(query);
      when(query.get()).thenAnswer((_) async => snapshot);
      when(snapshot.docs).thenReturn([]);
      await service.getDvcPointUsagesByGroupId('g');
      verify(query.where('contractId', isEqualTo: 'c1')).called(1);
    });

    test('契約IDで取得範囲を絞り込める', () async {
      final query = MockQuery<Map<String, dynamic>>();
      final snapshot = MockQuerySnapshot<Map<String, dynamic>>();
      when(mockCollection.where('groupId', isEqualTo: 'g1')).thenReturn(query);
      when(query.where('contractId', isEqualTo: 'c1')).thenReturn(query);
      when(query.get()).thenAnswer((_) async => snapshot);
      when(snapshot.docs).thenReturn([]);
      await service.getDvcPointUsagesByGroupId('g1', contractId: 'c1');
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
      when(mockQuery.orderBy('usageYearMonth', descending: false))
          .thenReturn(mockQuery);
      when(mockQuery.get()).thenAnswer((_) async => mockSnapshot);
      when(mockSnapshot.docs).thenReturn([mockDoc]);
      when(mockDoc.id).thenReturn('usage001');
      when(mockDoc.data()).thenReturn({
        'contractId': 'c1',
        'groupId': groupId,
        'usageYearMonth': Timestamp.fromDate(DateTime(2025, 10)),
        'usedPoint': 60,
        'memo': 'ホテル',
      });

      final result = await service.getDvcPointUsagesByGroupId(
        groupId,
        orderBy: const [OrderBy('usageYearMonth', descending: false)],
      );

      expect(result, hasLength(1));
      expect(result.first, isA<DvcPointUsageDto>());
      expect(result.first.usedPoint, 60);
      verify(mockQuery.orderBy('usageYearMonth', descending: false)).called(1);
    });

    test('取得例外を呼び出し元へ再送出する', () async {
      when(mockCollection.where('groupId', isEqualTo: anyNamed('isEqualTo')))
          .thenThrow(TestException('firestore error'));

      await expectLater(
        service.getDvcPointUsagesByGroupId('group001'),
        throwsA(isA<TestException>()),
      );
    });
  });
}
