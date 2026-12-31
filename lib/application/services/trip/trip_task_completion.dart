import 'package:memora/application/dtos/trip/task_dto.dart';

List<TaskDto> reopenParentsOfIncompleteTasks(List<TaskDto> tasks) {
  final parentsToReopen = {
    for (final task in tasks)
      if (!task.isCompleted) ?task.parentTaskId,
  };
  return [
    for (final task in tasks)
      if (task.isCompleted && parentsToReopen.contains(task.id))
        task.copyWith(isCompleted: false)
      else
        task,
  ];
}
