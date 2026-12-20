import 'package:memora_core/infrastructure/dvc/dvc_firestore_queries.dart';

import 'dvc_firestore_sdk_adapter.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:memora/application/dtos/dvc/dvc_point_usage_dto.dart';
import 'package:memora/application/queries/dvc/dvc_point_usage_query_service.dart';
import 'package:memora/core/app_logger.dart';
import 'package:memora/application/queries/order_by.dart';

class FirestoreDvcPointUsageQueryService implements DvcPointUsageQueryService {
  FirestoreDvcPointUsageQueryService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Future<List<DvcPointUsageDto>> getDvcPointUsagesByGroupId(
    String groupId, {
    List<OrderBy>? orderBy,
    String? contractId,
  }) async {
    try {
      return await DvcFirestoreQueries(DvcFirestoreSdkAdapter(_firestore).query)
          .getDvcPointUsagesByGroupId(
            groupId,
            orderBy: orderBy,
            contractId: contractId,
          );
    } catch (e, stack) {
      logger.e(
        'FirestoreDvcPointUsageQueryService.getDvcPointUsagesByGroupId: ${e.toString()}',
        error: e,
        stackTrace: stack,
      );
      rethrow;
    }
  }
}
