import 'dart:async';

import 'package:memora/application/exceptions/application_validation_exception.dart';
import 'package:memora/composition_root/providers/app_providers.dart';
import 'package:memora/composition_root/providers/trip_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:memora/application/dtos/group/group_member_dto.dart';
import 'package:memora/application/dtos/trip/task_dto.dart';
import 'package:memora/core/app_logger.dart';
import 'package:memora/presentation/features/trip/task_edit_bottom_sheet.dart';
import 'package:memora/presentation/features/trip/task_list.dart';
import 'package:memora/presentation/notifiers/trip/task_copy_notifier.dart';
import 'package:uuid/uuid.dart';

class TaskView extends HookConsumerWidget {
  const TaskView({
    super.key,
    required this.tripId,
    required this.tasks,
    required this.groupMembers,
    required this.onChanged,
    this.tripStartDate,
    this.onClose,
  });

  final String? tripId;
  final List<TaskDto> tasks;
  final List<GroupMemberDto> groupMembers;
  final FutureOr<void> Function(List<TaskDto>) onChanged;
  final DateTime? tripStartDate;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final taskNameController = useTextEditingController();
    final tasksState = useState<List<TaskDto>>(_normalizeOrder(tasks));
    final expandedParentIds = useState<Set<String>>({
      for (final task in tasks) ?task.parentTaskId,
    });
    final isSaving = useState(false);
    final errorMessage = useState<String?>(null);
    final copiedTripId = ref.watch(copiedTaskTripIdProvider);
    final clock = ref.watch(appClockProvider);
    final canCopy = tripId?.isNotEmpty ?? false;
    final canPaste = copiedTripId?.isNotEmpty ?? false;

    useEffect(() {
      tasksState.value = _normalizeOrder(tasks);
      return null;
    }, [tasks]);

    Future<bool> notifyChange(FutureOr<List<TaskDto>> Function() update) async {
      if (!context.mounted || isSaving.value) return false;
      final route = ModalRoute.of(context);
      isSaving.value = true;
      errorMessage.value = null;
      try {
        final updated = await update();
        if (!context.mounted || route?.isActive == false) return false;
        final parentsToReopen = {
          for (final task in updated)
            if (!task.isCompleted) ?task.parentTaskId,
        };
        final normalized = _normalizeOrder([
          for (final task in updated)
            if (task.isCompleted && parentsToReopen.contains(task.id))
              task.copyWith(isCompleted: false)
            else
              task,
        ]);
        await onChanged(normalized);
        if (!context.mounted || route?.isActive == false) return false;
        tasksState.value = normalized;
        return true;
      } on ApplicationValidationException catch (error) {
        if (context.mounted) errorMessage.value = error.message;
        return false;
      } catch (error, stackTrace) {
        logger.e('タスクの保存に失敗しました', error: error, stackTrace: stackTrace);
        if (context.mounted) {
          errorMessage.value = 'タスクの保存に失敗しました。旅行を開き直して再試行してください';
        }
        return false;
      } finally {
        if (context.mounted) isSaving.value = false;
      }
    }

    Future<void> showEditBottomSheet(TaskDto task) async {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (context) {
          return TaskEditBottomSheet(
            key: const Key('task_edit_bottom_sheet'),
            task: task,
            tasks: tasksState.value,
            groupMembers: groupMembers,
            tripStartDate: tripStartDate,
            clock: clock,
            onSaved: (updatedTask) async {
              final updated = List<TaskDto>.from(tasksState.value);
              final index = updated.indexWhere((t) => t.id == updatedTask.id);
              if (index != -1) {
                updated[index] = updatedTask;
                if (!await notifyChange(() => updated) && context.mounted) {
                  throw ApplicationValidationException(
                    errorMessage.value ?? 'タスクを保存できませんでした',
                  );
                }
              }
            },
          );
        },
      );
    }

    Future<bool> confirmPaste() async {
      final result = await showDialog<bool>(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text('タスクの置き換え確認'),
            content: const Text('ペーストすると現在のタスクが置き換わります。よろしいですか？'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('キャンセル'),
              ),
              ElevatedButton(
                key: const Key('task_paste_confirm_button'),
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('置き換える'),
              ),
            ],
          );
        },
      );
      return result ?? false;
    }

    Future<void> toggleCompletion(TaskDto task, bool? value) async {
      final isCompleted = value ?? false;
      final updated = List<TaskDto>.from(tasksState.value);
      final index = updated.indexWhere((t) => t.id == task.id);
      if (index == -1) {
        return;
      }
      updated[index] = task.copyWith(isCompleted: isCompleted);
      if (task.parentTaskId == null && isCompleted) {
        for (var i = 0; i < updated.length; i++) {
          final candidate = updated[i];
          if (candidate.parentTaskId == task.id && !candidate.isCompleted) {
            updated[i] = candidate.copyWith(isCompleted: true);
          }
        }
      }
      await notifyChange(() => updated);
    }

    Future<void> deleteTask(TaskDto task) async {
      final updated = tasksState.value.where((current) {
        return current.id != task.id && current.parentTaskId != task.id;
      }).toList();
      if (await notifyChange(() => updated) && context.mounted) {
        expandedParentIds.value = {...expandedParentIds.value}..remove(task.id);
      }
    }

    Future<bool> addTask(String name, {TaskDto? parent}) async {
      final trimmed = name.trim();
      if (trimmed.isEmpty) {
        errorMessage.value = 'タスク名を入力してください';
        return false;
      }
      final siblings = parent == null
          ? parentTasks(tasksState.value)
          : childrenOfParent(tasksState.value, parent.id);
      return notifyChange(
        () => [
          ...tasksState.value,
          TaskDto(
            id: const Uuid().v7(),
            tripId: tripId ?? '',
            orderIndex: siblings.length,
            name: trimmed,
            isCompleted: false,
            parentTaskId: parent?.id,
          ),
        ],
      );
    }

    void toggleCollapse(String taskId) {
      final next = {...expandedParentIds.value};
      if (!next.remove(taskId)) next.add(taskId);
      expandedParentIds.value = next;
    }

    String? memberName(String? memberId) {
      if (memberId == null) {
        return null;
      }
      final matched = groupMembers.where(
        (member) => member.memberId == memberId,
      );
      if (matched.isEmpty) {
        return null;
      }
      return matched.first.displayName;
    }

    Widget buildHeader() {
      return Row(
        children: [
          const Text(
            'タスク管理',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
          ),
          const Spacer(),
          IconButton(
            key: const Key('task_copy_button'),
            onPressed: canCopy
                ? () {
                    ref
                        .read(copiedTaskTripIdProvider.notifier)
                        .setTripId(tripId);
                  }
                : null,
            icon: const Icon(Icons.copy),
            tooltip: 'タスクをコピー',
          ),
          IconButton(
            key: const Key('task_paste_button'),
            onPressed: canPaste && !isSaving.value
                ? () async {
                    final copiedId = copiedTripId;
                    if (copiedId == null || copiedId.isEmpty) {
                      return;
                    }
                    final shouldReplace = await confirmPaste();
                    if (!shouldReplace || !context.mounted) return;
                    await notifyChange(() async {
                      try {
                        final copiedTasks = await ref
                            .read(getTasksByTripIdUsecaseProvider)
                            .execute(copiedId);
                        return _regenerateTasksForPaste(copiedTasks, tripId);
                      } catch (error, stackTrace) {
                        logger.e(
                          'タスクの取得に失敗しました',
                          error: error,
                          stackTrace: stackTrace,
                        );
                        throw ApplicationValidationException(
                          'タスクの取得に失敗しました: $error',
                        );
                      }
                    });
                  }
                : null,
            icon: const Icon(Icons.content_paste),
            tooltip: 'タスクをペースト',
          ),
          IconButton(
            onPressed: () {
              if (isSaving.value || onClose == null) {
                Navigator.of(context).maybePop();
              } else {
                onClose!();
              }
            },
            tooltip: isSaving.value ? '旅行編集を閉じる' : 'タスク管理を閉じる',
            icon: const Icon(Icons.close),
          ),
        ],
      );
    }

    Widget buildErrorBanner() {
      if (errorMessage.value == null) {
        return const SizedBox.shrink();
      }
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: Theme.of(context).colorScheme.error),
        ),
        child: Text(
          errorMessage.value!,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onErrorContainer,
            fontSize: 14,
          ),
        ),
      );
    }

    List<String> subtitleParts(TaskDto task) {
      final assigned = memberName(task.assignedMemberId);
      final dueDateLabel = task.dueDate != null
          ? '${task.dueDate!.year}/${task.dueDate!.month.toString().padLeft(2, '0')}/${task.dueDate!.day.toString().padLeft(2, '0')}'
          : null;
      final result = <String>[];
      if (assigned != null && assigned.isNotEmpty) {
        result.add('担当: $assigned');
      }
      if (dueDateLabel != null) {
        result.add('締切: $dueDateLabel');
      }
      if (task.memo != null && task.memo!.isNotEmpty) {
        result.add(task.memo!);
      }
      return result;
    }

    List<TaskDto> reorderChildren(
      List<TaskDto> children,
      int oldIndex,
      int newIndex,
    ) {
      final updatedChildren = List<TaskDto>.from(children);
      final moved = updatedChildren.removeAt(oldIndex);
      updatedChildren.insert(newIndex, moved);
      return updatedChildren
          .asMap()
          .entries
          .map((entry) => entry.value.copyWith(orderIndex: entry.key))
          .toList();
    }

    return Column(
      key: const Key('task_view_root'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildHeader(),
        const SizedBox(height: 12),
        buildErrorBanner(),
        if (errorMessage.value != null) const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                key: const Key('task_name_field'),
                controller: taskNameController,
                readOnly: isSaving.value,
                decoration: const InputDecoration(
                  labelText: 'タスク名',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: isSaving.value
                  ? null
                  : () async {
                      if (await addTask(taskNameController.text) &&
                          context.mounted) {
                        taskNameController.clear();
                      }
                    },
              child: const Text('追加'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Expanded(
          child: IgnorePointer(
            ignoring: isSaving.value,
            child: TaskList(
              tasks: tasksState.value,
              collapsedParentIds: {
                for (final parent in parentTasks(tasksState.value))
                  if (!expandedParentIds.value.contains(parent.id)) parent.id,
              },
              onAddChild: (parent, name) => addTask(name, parent: parent),
              subtitleBuilder: subtitleParts,
              onToggleCompletion: toggleCompletion,
              onToggleCollapse: toggleCollapse,
              onTapTask: (task) => showEditBottomSheet(task),
              onDeleteTask: deleteTask,
              onReorderParents: (oldIndex, newIndex) async {
                final parents = parentTasks(tasksState.value);
                final updatedParents = List<TaskDto>.from(parents);
                final moved = updatedParents.removeAt(oldIndex);
                updatedParents.insert(newIndex, moved);
                final normalizedParents = updatedParents
                    .asMap()
                    .entries
                    .map((entry) => entry.value.copyWith(orderIndex: entry.key))
                    .toList();
                final merged = <TaskDto>[];
                for (final parent in normalizedParents) {
                  merged.add(parent);
                  merged.addAll(childrenOfParent(tasksState.value, parent.id));
                }
                await notifyChange(() => merged);
              },
              onReorderChildren: (parentTask, oldIndex, newIndex) async {
                final children = childrenOfParent(
                  tasksState.value,
                  parentTask.id,
                );
                final normalizedChildren = reorderChildren(
                  children,
                  oldIndex,
                  newIndex,
                );
                await notifyChange(
                  () => [
                    ...tasksState.value.where(
                      (task) => task.parentTaskId != parentTask.id,
                    ),
                    ...normalizedChildren,
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

List<TaskDto> _normalizeOrder(List<TaskDto> tasks) {
  final parents = tasks.where((task) => task.parentTaskId == null).toList()
    ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));

  final normalized = <TaskDto>[];

  for (var i = 0; i < parents.length; i++) {
    final parent = parents[i].copyWith(orderIndex: i);
    normalized.add(parent);

    final children =
        tasks.where((task) => task.parentTaskId == parent.id).toList()
          ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));

    normalized.addAll(
      children.asMap().entries.map(
        (entry) => entry.value.copyWith(orderIndex: entry.key),
      ),
    );
  }

  final orphanChildren =
      tasks
          .where(
            (task) =>
                task.parentTaskId != null &&
                !parents.any((parent) => parent.id == task.parentTaskId),
          )
          .toList()
        ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));

  // 孤立した子タスクを親タスクに変換（parentTaskIdをnullに設定）
  normalized.addAll(
    orphanChildren.asMap().entries.map(
      (entry) => entry.value.copyWith(
        orderIndex: parents.length + entry.key,
        parentTaskId: null,
      ),
    ),
  );

  return normalized;
}

List<TaskDto> _regenerateTasksForPaste(List<TaskDto> tasks, String? tripId) {
  final uuid = const Uuid();
  final idMap = <String, String>{for (final task in tasks) task.id: uuid.v7()};

  return tasks.map((task) {
    final newParentId = task.parentTaskId == null
        ? null
        : idMap[task.parentTaskId];
    return task.copyWith(
      id: idMap[task.id]!,
      tripId: tripId ?? '',
      parentTaskId: newParentId,
    );
  }).toList();
}
