import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:memora/application/dtos/trip/task_dto.dart';
import 'package:memora/domain/entities/trip/task.dart';
import 'package:memora/infrastructure/mappers/firestore_mapper_value_parser.dart';
import 'package:memora/infrastructure/mappers/firestore_write_metadata.dart';

import 'package:memora_core/infrastructure/trip/task_firestore_mapper.dart';

class FirestoreTaskMapper {
  static TaskDto fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return TaskFirestoreMapper.fromFields(doc.id, {
      ...data,
      'dueDate': FirestoreMapperValueParser.asDateTime(data['dueDate']),
    });
  }

  static Map<String, dynamic> toCreateFirestore(
    Task task, {
    required String groupId,
  }) {
    final data = <String, dynamic>{
      'tripId': task.tripId,
      'groupId': groupId,
      'orderIndex': task.orderIndex,
      'parentTaskId': task.parentTaskId,
      'name': task.name,
      'isCompleted': task.isCompleted,
      'memo': task.memo,
      'assignedMemberId': task.assignedMemberId,
      ...FirestoreWriteMetadata.forCreate(),
    };

    data['dueDate'] = task.dueDate != null
        ? Timestamp.fromDate(task.dueDate!)
        : null;

    return data;
  }
}
