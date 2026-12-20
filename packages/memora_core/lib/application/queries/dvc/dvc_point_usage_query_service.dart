import 'package:memora_core/application/dtos/dvc/dvc_point_usage_dto.dart';
import 'package:memora_core/application/queries/order_by.dart';

abstract class DvcPointUsageQueryService {
  Future<List<DvcPointUsageDto>> getDvcPointUsagesByGroupId(
    String groupId, {
    List<OrderBy>? orderBy,
    String? contractId,
  });
}
