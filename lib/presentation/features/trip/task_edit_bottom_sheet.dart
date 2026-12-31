import 'dart:async';

import 'package:memora/application/exceptions/application_validation_exception.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:memora/application/dtos/group/group_member_dto.dart';
import 'package:memora/application/dtos/trip/task_dto.dart';
import 'package:memora/core/time/app_clock.dart';
import 'package:memora/presentation/helpers/date_picker_helper.dart';
import 'package:memora/presentation/shared/sheets/bottom_sheet_content_padding.dart';
import 'package:memora/presentation/shared/supported_year_range.dart';

class TaskEditBottomSheet extends HookWidget {
  const TaskEditBottomSheet({
    super.key,
    required this.task,
    required this.tasks,
    required this.groupMembers,
    required this.onSaved,
    this.tripStartDate,
    required this.clock,
  });

  final TaskDto task;
  final List<TaskDto> tasks;
  final List<GroupMemberDto> groupMembers;
  final FutureOr<void> Function(TaskDto) onSaved;
  final DateTime? tripStartDate;
  final AppClock clock;

  @override
  Widget build(BuildContext context) {
    final nameController = useTextEditingController(text: task.name);
    final memoController = useTextEditingController(text: task.memo ?? '');
    final dueDateState = useState<DateTime?>(task.dueDate);
    final assignedMemberState = useState<String?>(task.assignedMemberId);
    final parentTaskState = useState<String?>(task.parentTaskId);
    final errorMessage = useState<String?>(null);
    final effectiveClock = clock;
    final isSaving = useState(false);

    bool hasChildren(String taskId) {
      return tasks.any((t) => t.parentTaskId == taskId);
    }

    List<TaskDto> parentCandidates() {
      return tasks.where((candidate) {
        if (candidate.id == task.id) {
          return false;
        }
        if (candidate.parentTaskId != null &&
            candidate.id != task.parentTaskId) {
          return false;
        }
        return true;
      }).toList()..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
    }

    final filteredParentCandidates = useMemoized(() => parentCandidates(), [
      tasks,
      task.id,
      task.parentTaskId,
    ]);
    final selectedAssignedMemberId =
        groupMembers.any(
          (member) => member.memberId == assignedMemberState.value,
        )
        ? assignedMemberState.value
        : null;
    final selectedParentTaskId =
        filteredParentCandidates.any(
          (candidate) => candidate.id == parentTaskState.value,
        )
        ? parentTaskState.value
        : null;

    Future<void> pickDueDate() async {
      final selected = await DatePickerHelper.showCustomDatePicker(
        context,
        initialDate:
            dueDateState.value ?? tripStartDate ?? effectiveClock.now(),
        firstDate: DateTime(SupportedYearRange.firstYear),
        lastDate: DateTime(SupportedYearRange.lastYear),
      );
      if (selected != null) {
        dueDateState.value = selected;
      }
    }

    Future<void> save() async {
      if (isSaving.value) return;
      final trimmedName = nameController.text.trim();
      if (trimmedName.isEmpty) {
        errorMessage.value = 'タスク名を入力してください';
        return;
      }

      final parentTaskId = hasChildren(task.id)
          ? task.parentTaskId
          : selectedParentTaskId;
      final updated = task.copyWith(
        name: trimmedName,
        memo: memoController.text,
        dueDate: dueDateState.value,
        assignedMemberId: assignedMemberState.value,
        parentTaskId: parentTaskId,
      );
      final route = ModalRoute.of(context);
      isSaving.value = true;
      errorMessage.value = null;
      try {
        await onSaved(updated);
        if (context.mounted && route?.isCurrent == true) {
          Navigator.of(context).pop();
        }
      } on ApplicationValidationException catch (error) {
        if (context.mounted) errorMessage.value = error.message;
      } finally {
        if (context.mounted) isSaving.value = false;
      }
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

    return Padding(
      key: const Key('task_edit_bottom_sheet_content_padding'),
      padding: bottomSheetContentPadding(context),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            buildErrorBanner(),
            const SizedBox(height: 12),
            TextField(
              controller: nameController,
              readOnly: isSaving.value,
              decoration: const InputDecoration(
                labelText: 'タスク名',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            DropdownMenuFormField<String?>(
              selectOnly: true,
              menuStyle: const MenuStyle(
                alignment: AlignmentDirectional.bottomStart,
              ),
              requestFocusOnTap: false,
              expandedInsets: EdgeInsets.zero,
              key: const Key('assigned_member_dropdown'),
              enabled: !isSaving.value,
              initialSelection: selectedAssignedMemberId,
              label: const Text('担当者'),
              decorationBuilder: (context, controller) =>
                  const InputDecoration(border: OutlineInputBorder()),
              dropdownMenuEntries: [
                const DropdownMenuEntry<String?>(value: null, label: '未選択'),
                ...groupMembers.map(
                  (member) => DropdownMenuEntry(
                    value: member.memberId,
                    label: member.displayName,
                  ),
                ),
              ],
              onSelected: (value) {
                assignedMemberState.value = value;
              },
            ),
            const SizedBox(height: 16),
            DropdownMenuFormField<String?>(
              selectOnly: true,
              menuStyle: const MenuStyle(
                alignment: AlignmentDirectional.bottomStart,
              ),
              requestFocusOnTap: false,
              expandedInsets: EdgeInsets.zero,
              key: const Key('parent_task_dropdown'),
              initialSelection: selectedParentTaskId,
              label: const Text('親タスク'),
              decorationBuilder: (context, controller) =>
                  const InputDecoration(border: OutlineInputBorder()),
              dropdownMenuEntries: [
                const DropdownMenuEntry<String?>(value: null, label: 'なし'),
                ...filteredParentCandidates.map(
                  (candidate) => DropdownMenuEntry<String?>(
                    value: candidate.id,
                    label: candidate.name,
                  ),
                ),
              ],
              enabled: !isSaving.value && !hasChildren(task.id),
              onSelected: (value) {
                parentTaskState.value = value;
              },
            ),
            if (hasChildren(task.id))
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '子タスクがあるため親タスクは変更できません',
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    key: const Key('task_due_date_field'),
                    onTap: isSaving.value ? null : pickDueDate,
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: '締切日',
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.calendar_today),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: isSaving.value
                              ? null
                              : () => dueDateState.value = null,
                          tooltip: '締切日をクリア',
                        ),
                      ),
                      child: Text(
                        dueDateState.value != null
                            ? '${dueDateState.value!.year}/${dueDateState.value!.month.toString().padLeft(2, '0')}/${dueDateState.value!.day.toString().padLeft(2, '0')}'
                            : '選択してください',
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: memoController,
              readOnly: isSaving.value,
              decoration: const InputDecoration(
                labelText: 'メモ',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: isSaving.value
                      ? null
                      : () => Navigator.of(context).pop(),
                  child: const Text('キャンセル'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: isSaving.value ? null : save,
                  child: const Text('保存'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
