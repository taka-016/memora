import 'package:memora_core/infrastructure/dvc/dvc_firestore_queries.dart';

import 'dvc_firestore_sdk_adapter.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:memora/application/dtos/dvc/dvc_point_contract_dto.dart';
import 'package:memora/application/queries/dvc/dvc_point_contract_query_service.dart';
import 'package:memora/core/app_logger.dart';
import 'package:memora/application/queries/order_by.dart';

class FirestoreDvcPointContractQueryService
    implements DvcPointContractQueryService {
  FirestoreDvcPointContractQueryService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Future<List<DvcPointContractDto>> getDvcPointContractsByGroupId(
    String groupId, {
    List<OrderBy>? orderBy,
  }) async {
    try {
      return await DvcFirestoreQueries(DvcFirestoreSdkAdapter(_firestore).query)
          .getDvcPointContractsByGroupId(groupId, orderBy: orderBy);
    } catch (e, stack) {
      logger.e(
        'FirestoreDvcPointContractQueryService.getDvcPointContractsByGroupId: ${e.toString()}',
        error: e,
        stackTrace: stack,
      );
      rethrow;
    }
  }
}
