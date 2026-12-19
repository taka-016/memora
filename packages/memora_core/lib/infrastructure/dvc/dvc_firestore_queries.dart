import '../../application/dtos/dvc/dvc_point_contract_dto.dart';
import '../../application/dtos/dvc/dvc_point_usage_dto.dart';
import '../../application/dtos/dvc/dvc_limited_point_dto.dart';
import '../../application/queries/dvc/dvc_point_contract_query_service.dart';
import '../../application/queries/dvc/dvc_point_usage_query_service.dart';
import '../../application/queries/dvc/dvc_limited_point_query_service.dart';

import '../../application/queries/order_by.dart';
import 'dvc_firestore_mapper.dart';

typedef DvcFirestoreDocument = ({String id, Map<String, Object?> fields});
typedef DvcFirestoreQuery = Future<List<DvcFirestoreDocument>> Function(
  String collection,
  Map<String, String> filters,
  List<OrderBy> orderBy,
);

class DvcFirestoreQueries
    implements
        DvcPointContractQueryService,
        DvcPointUsageQueryService,
        DvcLimitedPointQueryService {
  const DvcFirestoreQueries(this._query);

  final DvcFirestoreQuery _query;

  @override
  Future<List<DvcPointContractDto>> getDvcPointContractsByGroupId(
    String groupId, {
    List<OrderBy>? orderBy,
  }) async {
    final docs = await _query('dvc_point_contracts', {
      'groupId': groupId,
    }, orderBy ?? const []);
    return [
      for (final doc in docs)
        DvcFirestoreMapper.fromPointContract(doc.id, doc.fields),
    ];
  }

  @override
  Future<List<DvcPointUsageDto>> getDvcPointUsagesByGroupId(
    String groupId, {
    List<OrderBy>? orderBy,
    String? contractId,
  }) async {
    final docs = await children(
      'dvc_point_usages',
      groupId,
      contractId,
      orderBy,
    );
    return [
      for (final doc in docs)
        DvcFirestoreMapper.fromPointUsage(doc.id, doc.fields),
    ];
  }

  @override
  Future<List<DvcLimitedPointDto>> getDvcLimitedPointsByGroupId(
    String groupId, {
    List<OrderBy>? orderBy,
    String? contractId,
  }) async {
    final docs = await children(
      'dvc_limited_points',
      groupId,
      contractId,
      orderBy,
    );
    return [
      for (final doc in docs)
        DvcFirestoreMapper.fromLimitedPoint(doc.id, doc.fields),
    ];
  }

  Future<List<DvcFirestoreDocument>> children(
    String collection,
    String groupId,
    String? contractId,
    List<OrderBy>? orderBy,
  ) async {
    final group = {'groupId': groupId};
    final ids = contractId != null
        ? [contractId]
        : (await _query(
            'dvc_point_contracts',
            group,
            const [],
          )).map((doc) => doc.id);
    final orders = orderBy ?? const <OrderBy>[];
    final docs = <DvcFirestoreDocument>[];
    for (final id in ids) {
      docs.addAll(
        await _query(collection, {...group, 'contractId': id}, orders),
      );
    }
    if (orders.isNotEmpty && docs.length > 1) {
      docs.sort((a, b) {
        for (final order in orders) {
          final comparison = (a.fields[order.field] as Comparable).compareTo(
            b.fields[order.field],
          );
          if (comparison != 0) {
            return order.descending ? -comparison : comparison;
          }
        }
        return 0;
      });
    }
    return docs;
  }
}
