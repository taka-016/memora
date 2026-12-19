import 'package:memora_core/application/dtos/dvc/dvc_limited_point_dto.dart';
import 'package:memora_core/application/queries/order_by.dart';

abstract class DvcLimitedPointQueryService {
  Future<List<DvcLimitedPointDto>> getDvcLimitedPointsByGroupId(
    String groupId, {
    List<OrderBy>? orderBy,
    String? contractId,
  });
}
