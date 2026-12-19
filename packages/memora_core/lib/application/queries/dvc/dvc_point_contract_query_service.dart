import 'package:memora_core/application/dtos/dvc/dvc_point_contract_dto.dart';
import 'package:memora_core/application/queries/order_by.dart';

abstract class DvcPointContractQueryService {
  Future<List<DvcPointContractDto>> getDvcPointContractsByGroupId(
    String groupId, {
    List<OrderBy>? orderBy,
  });
}
