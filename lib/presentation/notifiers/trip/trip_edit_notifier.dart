import 'package:memora/application/dtos/trip/itinerary_item_dto.dart';
import 'package:memora/application/dtos/trip/location_dto.dart';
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

  Future<void> saveTasks(List<TaskDto> tasks, TripEditSave onSave) {
    final tasksToSave = List<TaskDto>.unmodifiable(tasks);
    return _saveSection(
      'タスク',
      (trip) => trip.copyWith(tasks: tasksToSave),
      onSave,
    );
  }

  Future<void> saveItinerary(
    List<ItineraryItemDto> items,
    TripEditSave onSave,
  ) {
    final draft = state.draft;
    final previous = {
      for (final item in draft.itineraryItems ?? const <ItineraryItemDto>[])
        item.id: item,
    };
    final updated = {for (final item in items) item.id: item};
    final deletedIds = previous.keys.toSet().difference(updated.keys.toSet());
    final changed = items.where((item) => previous[item.id] != item).toList();
    final draftLocations = {
      for (final location in draft.locations ?? const <LocationDto>[])
        location.id: location,
    };

    return _saveSection('旅程', (trip) {
      final tripItems = {
        for (final item in trip.itineraryItems ?? const <ItineraryItemDto>[])
          if (!deletedIds.contains(item.id)) item.id: item,
      };
      final locations = {
        for (final location in trip.locations ?? const <LocationDto>[])
          location.id: location,
      };
      final replacedLocationIds = <String>{};

      for (final item in changed) {
        final previousLocationId = previous[item.id]?.locationId;
        final location = item.location;
        final locationChanged =
            previousLocationId != item.locationId ||
            (location != null && location != draftLocations[location.id]);
        final tripItem = tripItems[item.id];
        if (!locationChanged && tripItem != null) {
          tripItems[item.id] = item.copyWith(
            locationId: tripItem.locationId,
            location: tripItem.location,
          );
          continue;
        }

        tripItems[item.id] = item;
        final replacedLocationId = tripItem?.locationId;
        if (replacedLocationId != null &&
            replacedLocationId != item.locationId) {
          replacedLocationIds.add(replacedLocationId);
        }
        if (location != null) locations[location.id] = location;
      }

      replacedLocationIds.removeAll(
        tripItems.values.map((item) => item.locationId),
      );
      for (final id in replacedLocationIds) {
        locations.remove(id);
      }
      return trip.copyWith(
        itineraryItems: tripItems.values.toList(),
        locations: locations.values.toList(),
      );
    }, onSave);
  }

  Future<void> _saveSection(
    String section,
    TripEntryDto Function(TripEntryDto) update,
    TripEditSave onSave,
  ) async {
    final failure = ApplicationValidationException(
      '${section}の保存を実行できませんでした。もう一度お試しください',
    );
    if (state.isSaving) throw failure;

    final saved = state.saved;
    if (saved.id.isEmpty) {
      updateDraft(update(state.draft));
      return;
    }

    final succeeded = await _runSave(() async {
      final updated = update(saved);
      if (!await onSave(updated)) return false;
      if (!ref.mounted) return true;

      final version = updated.version;
      final savedTrip = updated.copyWith(
        version: version == null ? null : version + 1,
      );
      state = state.copyWith(
        saved: savedTrip,
        draft: update(state.draft).copyWith(version: savedTrip.version),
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
