import 'package:memora_core/infrastructure/dvc/dvc_firestore_queries.dart';

import 'dvc_firestore_sdk_adapter.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:memora/application/dtos/dvc/dvc_limited_point_dto.dart';
import 'package:memora/application/queries/dvc/dvc_limited_point_query_service.dart';
import 'package:memora/core/app_logger.dart';
import 'package:memora/application/queries/order_by.dart';

class FirestoreDvcLimitedPointQueryService
    implements DvcLimitedPointQueryService {
  FirestoreDvcLimitedPointQueryService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Future<List<DvcLimitedPointDto>> getDvcLimitedPointsByGroupId(
    String groupId, {
    List<OrderBy>? orderBy,
    String? contractId,
  }) async {
    try {
      return await DvcFirestoreQueries(DvcFirestoreSdkAdapter(_firestore).query)
          .getDvcLimitedPointsByGroupId(
            groupId,
            orderBy: orderBy,
            contractId: contractId,
          );
    } catch (e, stack) {
      logger.e(
        'FirestoreDvcLimitedPointQueryService.getDvcLimitedPointsByGroupId: ${e.toString()}',
        error: e,
        stackTrace: stack,
      );
      rethrow;
    }
  }
}
