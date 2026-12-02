import 'dart:async';

import 'package:memora/composition_root/providers/android_widget_providers.dart';
import 'package:memora/core/app_logger.dart';
import 'package:memora/composition_root/providers/trip_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memora/application/dtos/trip/trip_entry_dto.dart';
import 'package:memora/presentation/features/timeline/timeline_trip_entries_provider.dart';
import 'package:memora/composition_root/providers/calendar_itinerary_providers.dart';
import 'package:memora/presentation/notifiers/calendar/multi_group_calendar_notifier.dart';

final tripEntryMutationCoordinatorProvider =
    Provider<TripEntryMutationCoordinator>((ref) {
      return TripEntryMutationCoordinator._(
        createTripEntry: (tripEntry) {
          return ref.read(createTripEntryUsecaseProvider).execute(tripEntry);
        },
        updateTripEntry: (tripEntry) {
          return ref.read(updateTripEntryUsecaseProvider).execute(tripEntry);
        },
        deleteTripEntry: (tripEntryId, {expectedVersion}) {
          return ref
              .read(deleteTripEntryUsecaseProvider)
              .execute(tripEntryId, expectedVersion: expectedVersion);
        },
        refreshWidget: () =>
            ref.read(refreshSelectedCalendarWidgetCacheProvider)(force: false),
        applyTripChange: (id, trip) =>
            ref.read(applyCalendarTripChangeProvider)(id, trip),
        onTripEntriesChanged: () {
          ref.invalidate(timelineTripEntriesProvider);
          if (ref.read(multiGroupCalendarNotifierProvider.exists)) {
            ref
                .read(multiGroupCalendarNotifierProvider.notifier)
                .refreshItineraries();
          }
        },
      );
    });

class TripEntryMutationCoordinator {
  Future<void> refreshAfterMutation({
    required String tripId,
    TripEntryDto? trip,
  }) async {
    try {
      await _applyTripChange(tripId, trip);
    } catch (error, stack) {
      logger.w('旅程の共有キャッシュ更新に失敗しました', error: error, stackTrace: stack);
    }
    _onTripEntriesChanged();
    unawaited(_refreshWidgetAfterMutation());
  }

  TripEntryMutationCoordinator._({
    required this._createTripEntry,
    required this._updateTripEntry,
    required this._deleteTripEntry,
    required this._onTripEntriesChanged,
    required this._refreshWidget,
    required this._applyTripChange,
  });

  final Future<String> Function(TripEntryDto) _createTripEntry;
  final Future<void> Function(TripEntryDto) _updateTripEntry;
  final Future<void> Function(String, {int? expectedVersion}) _deleteTripEntry;
  final void Function() _onTripEntriesChanged;
  final Future<void> Function() _refreshWidget;
  final Future<void> Function(String, TripEntryDto?) _applyTripChange;

  Future<void> _refreshWidgetAfterMutation() async {
    try {
      await _refreshWidget();
    } catch (error, stackTrace) {
      logger.w('保存後のウィジェット更新に失敗しました', error: error, stackTrace: stackTrace);
    }
  }

  Future<String> createTripEntry(TripEntryDto tripEntry) async {
    final id = await _createTripEntry(tripEntry);
    await refreshAfterMutation(
      tripId: id,
      trip: tripEntry.copyWith(id: id),
    );
    return id;
  }

  Future<void> updateTripEntry(TripEntryDto tripEntry) async {
    await _updateTripEntry(tripEntry);
    await refreshAfterMutation(tripId: tripEntry.id, trip: tripEntry);
  }

  Future<void> deleteTripEntry(
    String tripEntryId, {
    int? expectedVersion,
  }) async {
    await _deleteTripEntry(tripEntryId, expectedVersion: expectedVersion);
    await refreshAfterMutation(tripId: tripEntryId);
  }
}
