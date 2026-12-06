import 'dart:async';

import 'package:memora/composition_root/providers/android_widget_providers.dart';
import 'package:memora/core/app_logger.dart';
import 'package:memora/composition_root/providers/trip_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memora/application/dtos/trip/trip_entry_dto.dart';
import 'package:memora/presentation/notifiers/map/map_visit_session.dart';
import 'package:memora/presentation/notifiers/member/current_member_notifier.dart';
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
        captureMapVisitSession: () {
          if (!ref.read(currentMemberNotifierProvider.exists)) {
            return () => null;
          }
          final member = ref.read(currentMemberNotifierProvider).member;
          if (member == null) return () => null;
          return () {
            if (!ref.mounted || !ref.read(mapVisitSessionProvider.exists)) {
              return null;
            }
            final current = ref.read(currentMemberNotifierProvider).member;
            if (current?.id != member.id ||
                current?.accountId != member.accountId) {
              return null;
            }
            return ref.read(mapVisitSessionProvider);
          };
        },
        captureTripChange: () => ref.read(captureCalendarTripChangeProvider)(),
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
    String? groupId,
    required ApplyCalendarTripChange applyTripChange,
    MapVisitSession? mapVisitSession,
  }) async {
    final affectedGroup = groupId ?? trip?.groupId;
    try {
      if (affectedGroup != null) {
        mapVisitSession?.invalidateTrip(
          affectedGroup,
          tripId,
          trip?.locations ?? const [],
        );
      }
    } catch (error, stack) {
      logger.w('地図のキャッシュ更新に失敗しました', error: error, stackTrace: stack);
    }
    try {
      await applyTripChange(tripId, trip, groupId: groupId ?? trip?.groupId);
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
    required this._captureTripChange,
    required this.captureMapVisitSession,
  });

  final Future<String> Function(TripEntryDto) _createTripEntry;
  final Future<void> Function(TripEntryDto) _updateTripEntry;
  final Future<void> Function(String, {int? expectedVersion}) _deleteTripEntry;
  final void Function() _onTripEntriesChanged;
  final Future<void> Function() _refreshWidget;
  final ApplyCalendarTripChange Function() _captureTripChange;
  final MapVisitSession? Function() Function() captureMapVisitSession;

  Future<void> _refreshWidgetAfterMutation() async {
    try {
      await _refreshWidget();
    } catch (error, stackTrace) {
      logger.w('保存後のウィジェット更新に失敗しました', error: error, stackTrace: stackTrace);
    }
  }

  Future<String> createTripEntry(TripEntryDto tripEntry) async {
    final apply = _captureTripChange();
    final mapVisitSession = captureMapVisitSession();
    final id = await _createTripEntry(tripEntry);
    await refreshAfterMutation(
      tripId: id,
      applyTripChange: apply,
      mapVisitSession: mapVisitSession(),
      trip: tripEntry.copyWith(id: id),
    );
    return id;
  }

  Future<void> updateTripEntry(TripEntryDto tripEntry) async {
    final apply = _captureTripChange();
    final mapVisitSession = captureMapVisitSession();
    await _updateTripEntry(tripEntry);
    await refreshAfterMutation(
      tripId: tripEntry.id,
      trip: tripEntry,
      applyTripChange: apply,
      mapVisitSession: mapVisitSession(),
    );
  }

  Future<void> deleteTripEntry(
    String tripEntryId, {
    int? expectedVersion,
    required String groupId,
  }) async {
    final apply = _captureTripChange();
    final mapVisitSession = captureMapVisitSession();
    await _deleteTripEntry(tripEntryId, expectedVersion: expectedVersion);
    await refreshAfterMutation(
      tripId: tripEntryId,
      groupId: groupId,
      applyTripChange: apply,
      mapVisitSession: mapVisitSession(),
    );
  }
}
