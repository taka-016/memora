import 'dart:async';

import 'package:memora/composition_root/providers/calendar_itinerary_providers.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';
import 'package:memora/application/dtos/trip/trip_entry_dto.dart';
import 'package:memora/application/dtos/trip/itinerary_item_dto.dart';
import 'package:memora/application/dtos/trip/location_dto.dart';
import 'package:memora/application/exceptions/application_validation_exception.dart';
import 'package:memora/composition_root/providers/trip_providers.dart';
import 'package:memora/presentation/features/trip/trip_entry_mutation_coordinator.dart';
import 'package:memora/core/app_logger.dart';
import 'package:memora/presentation/notifiers/trip/trip_management_notifier.dart';

part 'calendar_itinerary_editor_notifier.g.dart';

final afterCalendarItinerarySavedProvider =
    Provider<Future<void> Function(TripEntryDto) Function()>(
      (ref) => () {
        final apply = ref.read(captureCalendarTripChangeProvider)();
        final coordinator = ref.read(tripEntryMutationCoordinatorProvider);
        final mapVisitSession = coordinator.captureMapVisitSession();
        return (trip) async {
          ref.invalidate(tripManagementNotifierProvider);
          await coordinator.refreshAfterMutation(
            tripId: trip.id,
            trip: trip,
            applyTripChange: apply,
            mapVisitSession: mapVisitSession(),
          );
        };
      },
    );

class CalendarItineraryEditorState {
  CalendarItineraryEditorState({
    this.trip,
    this.item,
    List<LocationDto> locations = const [],
    this.isLoading = false,
    this.isSaving = false,
    this.error = '',
  }) : locations = List.unmodifiable(locations);
  final TripEntryDto? trip;
  final ItineraryItemDto? item;
  final List<LocationDto> locations;
  final bool isLoading;
  final bool isSaving;
  final String error;
  CalendarItineraryEditorState copyWith({
    TripEntryDto? trip,
    ItineraryItemDto? item,
    List<LocationDto>? locations,
    bool? isLoading,
    bool? isSaving,
    String? error,
  }) => CalendarItineraryEditorState(
    trip: trip ?? this.trip,
    item: item ?? this.item,
    locations: locations ?? this.locations,
    isLoading: isLoading ?? this.isLoading,
    isSaving: isSaving ?? this.isSaving,
    error: error ?? this.error,
  );
}

@riverpod
class CalendarItineraryEditorNotifier
    extends _$CalendarItineraryEditorNotifier {
  @override
  CalendarItineraryEditorState build(
    String groupId,
    String tripId,
    String? itemId,
    DateTime date,
  ) {
    unawaited(_loadTrip());
    return CalendarItineraryEditorState(isLoading: true);
  }

  Future<void> load() async {
    state = state.copyWith(isLoading: true, error: '');
    await _loadTrip();
  }

  Future<void> _loadTrip() async {
    try {
      final trip = await ref
          .read(getTripEntryByIdUsecaseProvider)
          .execute(tripId);
      if (!ref.mounted) return;
      final existing = trip?.itineraryItems
          ?.where((item) => item.id == itemId)
          .firstOrNull;
      if (trip == null ||
          trip.groupId != groupId ||
          (itemId != null && existing == null)) {
        throw const ApplicationValidationException('指定された旅行または旅程が見つかりませんでした');
      }
      final item =
          existing ??
          ItineraryItemDto(
            id: const Uuid().v7(),
            tripId: tripId,
            name: '',
            startDateTime: DateTime(date.year, date.month, date.day),
          );
      state = CalendarItineraryEditorState(
        trip: trip,
        item: item,
        locations: trip.locations ?? const [],
      );
    } catch (error) {
      if (!ref.mounted) return;
      state = state.copyWith(
        isLoading: false,
        error: error is ApplicationValidationException
            ? error.message
            : '旅行の詳細を取得できませんでした。再試行してください',
      );
    }
  }

  Future<LocationDto> upsertLocation(LocationDto location) async {
    if (state.isSaving) return location;
    state = state.copyWith(
      locations: [
        for (final current in state.locations)
          if (current.id != location.id) current,
        location,
      ],
    );
    return location;
  }

  Future<void> unassignLocation(LocationDto location) async {
    if (state.isSaving) return;
    if (state.trip?.itineraryItems?.any(
          (item) => item.id != itemId && item.locationId == location.id,
        ) ==
        true) {
      return;
    }
    state = state.copyWith(
      locations: state.locations
          .where((current) => current.id != location.id)
          .toList(),
    );
  }

  Future<bool> save(ItineraryItemDto item) async {
    if (state.isSaving || state.trip == null) return false;
    final previous = state.trip!.itineraryItems
        ?.where((current) => current.id == item.id)
        .firstOrNull;
    final previousLocation = previous?.locationId;
    final originalLocationIds = {
      for (final location in state.trip!.locations ?? <LocationDto>[])
        location.id,
    };
    final locations = [
      for (final location in state.locations)
        if (originalLocationIds.contains(location.id) ||
            location.id == item.locationId)
          location,
    ];
    if (previousLocation != null &&
        previousLocation != item.locationId &&
        !state.trip!.itineraryItems!.any(
          (current) =>
              current.id != item.id && current.locationId == previousLocation,
        )) {
      locations.removeWhere((location) => location.id == previousLocation);
    }
    state = state.copyWith(item: item, isSaving: true, error: '');
    final afterSaved = ref.read(afterCalendarItinerarySavedProvider)();
    TripEntryDto saved;
    try {
      saved = await ref
          .read(saveCalendarItineraryItemUsecaseProvider)
          .execute(
            state.trip!,
            item,
            isNew: itemId == null,
            locations: locations,
          );
    } catch (error) {
      if (ref.mounted) {
        state = state.copyWith(
          isSaving: false,
          error: error is ApplicationValidationException
              ? error.message
              : '保存できませんでした。変更が競合している場合は開き直してください',
        );
      }
      return false;
    }
    try {
      await afterSaved(saved);
    } catch (error, stack) {
      logger.w('旅程保存後の表示更新に失敗しました', error: error, stackTrace: stack);
    }
    if (ref.mounted) state = state.copyWith(isSaving: false);
    return true;
  }
}
