import 'package:memora_core/application/dtos/trip/task_dto.dart';

class TaskFirestoreMapper {
  static TaskDto fromFields(String id, Map<String, Object?> data) {
    return TaskDto(
      id: id,
      tripId: data['tripId'] as String? ?? '',
      orderIndex: data['orderIndex'] is num
          ? (data['orderIndex'] as num).toInt()
          : 0,
      parentTaskId: data['parentTaskId'] as String?,
      name: data['name'] as String? ?? '',
      isCompleted: data['isCompleted'] as bool? ?? false,
      dueDate: data['dueDate'] as DateTime?,
      memo: data['memo'] as String?,
      assignedMemberId: data['assignedMemberId'] as String?,
    );
  }
}
