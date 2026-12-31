import 'package:memora/application/dtos/trip/trip_entry_dto.dart';

class TripEditState {
  const TripEditState({
    required this.saved,
    required this.draft,
    this.isSavingTasks = false,
  });

  final TripEntryDto saved;
  final TripEntryDto draft;
  final bool isSavingTasks;

  bool get isDirty => draft != saved;

  TripEditState copyWith({
    TripEntryDto? saved,
    TripEntryDto? draft,
    bool? isSavingTasks,
  }) {
    return TripEditState(
      saved: saved ?? this.saved,
      draft: draft ?? this.draft,
      isSavingTasks: isSavingTasks ?? this.isSavingTasks,
    );
  }
}
