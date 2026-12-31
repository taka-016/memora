import 'package:memora_core/application/dtos/trip/task_dto.dart';
import 'package:memora_core/application/queries/order_by.dart';

abstract class TaskQueryService {
  Future<List<TaskDto>> getTasksByTripId(
    String tripId, {
    List<OrderBy>? orderBy,
  });
}
