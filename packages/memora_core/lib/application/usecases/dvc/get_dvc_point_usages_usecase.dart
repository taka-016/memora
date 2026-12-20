import 'package:memora_core/application/dtos/dvc/dvc_point_usage_dto.dart';
import 'package:memora_core/application/queries/dvc/dvc_point_usage_query_service.dart';
import 'package:memora_core/application/queries/order_by.dart';

class GetDvcPointUsagesUsecase {
  final DvcPointUsageQueryService _dvcPointUsageQueryService;

  GetDvcPointUsagesUsecase(this._dvcPointUsageQueryService);

  Future<List<DvcPointUsageDto>> execute(
    String groupId, {
    String? contractId,
    List<String>? contractIds,
  }) async {
    if (contractIds != null && contractId == null) {
      final docs = [
        for (final id in contractIds) ...await execute(groupId, contractId: id),
      ];
      return docs..sort((a, b) => a.usageYearMonth.compareTo(b.usageYearMonth));
    }
    return await _dvcPointUsageQueryService.getDvcPointUsagesByGroupId(
      groupId,
      contractId: contractId,
      orderBy: [const OrderBy('usageYearMonth', descending: false)],
    );
  }
}
