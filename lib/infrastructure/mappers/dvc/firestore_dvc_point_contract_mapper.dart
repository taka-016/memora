import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:memora/application/dtos/dvc/dvc_point_contract_dto.dart';
import 'package:memora/domain/entities/dvc/dvc_point_contract.dart';
import 'package:memora_core/infrastructure/dvc/dvc_firestore_mapper.dart';

import '../../queries/dvc/dvc_firestore_sdk_adapter.dart';

import 'package:memora/infrastructure/mappers/firestore_write_metadata.dart';

class FirestoreDvcPointContractMapper {
  static DvcPointContractDto fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) => DvcFirestoreMapper.fromPointContract(
    doc.id,
    decodeDvcFirestoreFields(doc.data() ?? {}),
  );

  static Map<String, dynamic> toCreateFirestore(DvcPointContract contract) {
    return {
      'groupId': contract.groupId,
      'contractName': contract.contractName,
      'contractStartYearMonth': Timestamp.fromDate(
        DvcFirestoreMapper.toStoredYearMonth(contract.contractStartYearMonth),
      ),
      'contractEndYearMonth': Timestamp.fromDate(
        DvcFirestoreMapper.toStoredYearMonth(contract.contractEndYearMonth),
      ),
      'useYearStartMonth': contract.useYearStartMonth,
      'annualPoint': contract.annualPoint,
      'version': 1,
      ...FirestoreWriteMetadata.forCreate(),
    };
  }

  static Map<String, dynamic> toUpdateFirestore(DvcPointContract contract) {
    final data = toCreateFirestore(contract)..remove('createdAt');
    data['version'] = contract.version == null ? null : contract.version! + 1;
    return data;
  }
}
