import 'package:memora_core/application/dtos/dvc/dvc_point_contract_dto.dart';
import 'package:memora_core/application/queries/dvc/dvc_point_contract_query_service.dart';
import 'package:memora_core/application/queries/order_by.dart';

class GetDvcPointContractsUsecase {
  GetDvcPointContractsUsecase(this._dvcPointContractQueryService);

  final DvcPointContractQueryService _dvcPointContractQueryService;

  Future<List<DvcPointContractDto>> execute(String groupId) async {
    return _dvcPointContractQueryService.getDvcPointContractsByGroupId(
      groupId,
      orderBy: [const OrderBy('contractName', descending: false)],
    );
  }
}
