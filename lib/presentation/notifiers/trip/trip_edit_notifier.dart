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

  Future<bool> saveDraft(TripEntryDto draft, TripEditSave onSave) =>
      _runSave(() => onSave(draft));

  Future<void> saveTasks(List<TaskDto> tasks, TripEditSave onSave) async {
    const failure = ApplicationValidationException(
      'タスクの保存を実行できませんでした。もう一度お試しください',
    );
    if (state.isSaving) throw failure;

    final tasksToSave = List<TaskDto>.unmodifiable(tasks);
    final saved = state.saved;
    if (saved.id.isEmpty) {
      updateDraft(state.draft.copyWith(tasks: tasksToSave));
      return;
    }

    final succeeded = await _runSave(() async {
      final updated = saved.copyWith(tasks: tasksToSave);
      if (!await onSave(updated)) return false;
      if (!ref.mounted) return true;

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
      return true;
    });
    if (!succeeded) throw failure;
  }

  Future<bool> _runSave(Future<bool> Function() save) async {
    if (state.isSaving) return false;
    state = state.copyWith(isSaving: true);
    try {
      return await save();
    } finally {
      if (ref.mounted) state = state.copyWith(isSaving: false);
    }
  }
}
