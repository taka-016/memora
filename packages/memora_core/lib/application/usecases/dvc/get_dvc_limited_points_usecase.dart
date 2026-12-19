import 'package:memora_core/application/dtos/dvc/dvc_limited_point_dto.dart';
import 'package:memora_core/application/queries/dvc/dvc_limited_point_query_service.dart';
import 'package:memora_core/application/queries/order_by.dart';

class GetDvcLimitedPointsUsecase {
  GetDvcLimitedPointsUsecase(this._dvcLimitedPointQueryService);

  final DvcLimitedPointQueryService _dvcLimitedPointQueryService;

  Future<List<DvcLimitedPointDto>> execute(
    String groupId, {
    String? contractId,
    List<String>? contractIds,
  }) async {
    if (contractIds != null && contractId == null) {
      final docs = [
        for (final id in contractIds) ...await execute(groupId, contractId: id),
      ];
      return docs..sort((a, b) => a.startYearMonth.compareTo(b.startYearMonth));
    }
    return _dvcLimitedPointQueryService.getDvcLimitedPointsByGroupId(
      groupId,
      contractId: contractId,
      orderBy: [const OrderBy('startYearMonth', descending: false)],
    );
  }
}
