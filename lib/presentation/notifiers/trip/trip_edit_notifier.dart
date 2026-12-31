import 'package:memora/application/dtos/trip/task_dto.dart';
import 'package:memora/application/dtos/trip/trip_entry_dto.dart';
import 'package:memora/application/exceptions/application_validation_exception.dart';
import 'package:memora/presentation/notifiers/trip/trip_edit_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'trip_edit_notifier.g.dart';

typedef TripEditSave = Future<bool> Function(TripEntryDto tripEntry);

@riverpod
class TripEditNotifier extends _$TripEditNotifier {
  @override
  TripEditState build(Object session, TripEntryDto initialTrip) {
    return TripEditState(saved: initialTrip, draft: initialTrip);
  }

  void updateDraft(TripEntryDto draft) {
    state = state.copyWith(draft: draft);
  }

  Future<void> saveTasks(List<TaskDto> tasks, TripEditSave onSave) async {
    final tasksToSave = List<TaskDto>.unmodifiable(tasks);
    final saved = state.saved;
    if (saved.id.isEmpty) {
      updateDraft(state.draft.copyWith(tasks: tasksToSave));
      return;
    }

    const failure = ApplicationValidationException(
      'タスクの保存を実行できませんでした。もう一度お試しください',
    );
    if (state.isSavingTasks) throw failure;

    state = state.copyWith(isSavingTasks: true);
    try {
      final updated = saved.copyWith(tasks: tasksToSave);
      if (!await onSave(updated)) throw failure;
      if (!ref.mounted) return;

      final version = updated.version;
      final savedTrip = updated.copyWith(
        version: version == null ? null : version + 1,
      );
      state = state.copyWith(
        saved: savedTrip,
        draft: state.draft.copyWith(
          tasks: tasksToSave,
          version: savedTrip.version,
        ),
      );
    } finally {
      if (ref.mounted) state = state.copyWith(isSavingTasks: false);
    }
  }
}
