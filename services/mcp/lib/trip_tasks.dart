import 'package:memora_core/application/dtos/trip/task_dto.dart';

import 'group_selection.dart';

typedef TripTaskLoader = Future<List<TaskDto>?> Function(
  String groupId,
  String tripId,
);

class TripTasks {
  const TripTasks(this.loadGroups, this.load);

  final GroupLoader loadGroups;
  final TripTaskLoader load;

  static const name = 'get_trip_tasks';
  static const schema = {
    'name': name,
    'description':
        '旅行のタスクと完了状態を取得する。'
        'get_calendar_eventsのtripsにあるtripIdを使う。'
        'groupNamesが返ったら利用者に確認する。'
        'dueDateはUTCの日時。締切日は利用者の表示地域に変換してから日付を読み取る。',
    'annotations': {'readOnlyHint': true},
    'inputSchema': {
      'type': 'object',
      'properties': {
        'groupName': {'type': 'string', 'description': '所属グループ名（省略可）'},
        'tripId': {'type': 'string', 'description': '旅行ID'},
      },
      'required': ['tripId'],
      'additionalProperties': false,
    },
  };

  Future<Map<String, Object>?> execute(
    String uid,
    Map<String, Object?> input,
  ) async {
    final tripId = input['tripId'];
    if (tripId is! String ||
        tripId.trim().isEmpty ||
        tripId.contains('/') ||
        tripId == '.' ||
        tripId == '..') {
      throw const FormatException('有効な旅行IDを指定してください。');
    }

    final (group, response) = await selectGroup(
      loadGroups,
      uid,
      parseGroupName(input['groupName']),
      {'tripId': tripId},
      scopeLabel: '旅行ID',
    );
    if (group == null) return response;
    final tasks = await load(group.key, tripId);
    if (tasks == null) {
      throw const FormatException('所属グループに指定された旅行が見つかりません。');
    }
    return {
      'groupName': group.value,
      'tripId': tripId,
      'tasks': [
        for (final task in tasks)
          {
            'id': task.id,
            'name': task.name,
            'isCompleted': task.isCompleted,
            'parentTaskId': task.parentTaskId,
            'dueDate': task.dueDate?.toUtc().toIso8601String(),
            'memo': task.memo,
            'assignedMemberId': task.assignedMemberId,
          },
      ],
    };
  }
}
