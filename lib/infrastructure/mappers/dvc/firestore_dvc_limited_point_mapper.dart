import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:memora/application/dtos/dvc/dvc_limited_point_dto.dart';
import 'package:memora/domain/entities/dvc/dvc_limited_point.dart';
import 'package:memora_core/infrastructure/dvc/dvc_firestore_mapper.dart';

import '../../queries/dvc/dvc_firestore_sdk_adapter.dart';

import 'package:memora/infrastructure/mappers/firestore_write_metadata.dart';

class FirestoreDvcLimitedPointMapper {
  static DvcLimitedPointDto fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) => DvcFirestoreMapper.fromLimitedPoint(
    doc.id,
    decodeDvcFirestoreFields(doc.data() ?? {}),
  );

  static Map<String, dynamic> toCreateFirestore(DvcLimitedPoint limitedPoint) {
    return {
      'groupId': limitedPoint.groupId,
      'contractId': limitedPoint.contractId,
      'startYearMonth': Timestamp.fromDate(
        DvcFirestoreMapper.toStoredYearMonth(limitedPoint.startYearMonth),
      ),
      'endYearMonth': Timestamp.fromDate(
        DvcFirestoreMapper.toStoredYearMonth(limitedPoint.endYearMonth),
      ),
      'point': limitedPoint.point,
      'memo': limitedPoint.memo,
      ...FirestoreWriteMetadata.forCreate(),
    };
  }
}
