import 'package:memora/application/dtos/trip/trip_entry_dto.dart';

class TripEditState {
  const TripEditState({
    required this.saved,
    required this.draft,
    this.isSaving = false,
  });

  final TripEntryDto saved;
  final TripEntryDto draft;
  final bool isSaving;

  bool get isDirty => draft != saved;

  TripEditState copyWith({
    TripEntryDto? saved,
    TripEntryDto? draft,
    bool? isSaving,
  }) {
    return TripEditState(
      saved: saved ?? this.saved,
      draft: draft ?? this.draft,
      isSaving: isSaving ?? this.isSaving,
    );
  }
}
