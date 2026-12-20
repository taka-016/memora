import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:memora/application/dtos/dvc/dvc_point_usage_dto.dart';
import 'package:memora/domain/entities/dvc/dvc_point_usage.dart';
import 'package:memora_core/infrastructure/dvc/dvc_firestore_mapper.dart';

import '../../queries/dvc/dvc_firestore_sdk_adapter.dart';

import 'package:memora/infrastructure/mappers/firestore_write_metadata.dart';

class FirestoreDvcPointUsageMapper {
  static DvcPointUsageDto fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) => DvcFirestoreMapper.fromPointUsage(
    doc.id,
    decodeDvcFirestoreFields(doc.data() ?? {}),
  );

  static Map<String, dynamic> toCreateFirestore(DvcPointUsage pointUsage) {
    return {
      'groupId': pointUsage.groupId,
      'contractId': pointUsage.contractId,
      'usageYearMonth': Timestamp.fromDate(
        DvcFirestoreMapper.toStoredYearMonth(pointUsage.usageYearMonth),
      ),
      'usedPoint': pointUsage.usedPoint,
      'memo': pointUsage.memo,
      ...FirestoreWriteMetadata.forCreate(),
    };
  }
}
