import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:memora/application/dtos/trip/trip_entry_dto.dart';
import 'package:memora/composition_root/providers/app_providers.dart';
import 'package:memora/composition_root/providers/trip_providers.dart';
import 'package:memora/presentation/notifiers/calendar/calendar_group_settings_notifier.dart';

part 'calendar_trip_selection_notifier.g.dart';

class CalendarTripSelectionState {
  CalendarTripSelectionState({
    required this.year,
    List<TripEntryDto> trips = const [],
    this.isLoading = false,
    this.error = '',
  }) : trips = List.unmodifiable(trips);
  final int year;
  final List<TripEntryDto> trips;
  final bool isLoading;
  final String error;
}

@riverpod
class CalendarTripSelectionNotifier extends _$CalendarTripSelectionNotifier {
  int _request = 0;
  @override
  CalendarTripSelectionState build(Object session) {
    final year = ref.read(appClockProvider).now().year;
    ref.listen(calendarGroupSettingsNotifierProvider, (_, _) {
      unawaited(selectYear(state.year));
    });
    Future.microtask(() => selectYear(year));
    return CalendarTripSelectionState(year: year, isLoading: true);
  }

  Future<void> selectYear(int year) async {
    final request = ++_request;
    state = CalendarTripSelectionState(year: year, isLoading: true);
    final groups = ref
        .read(calendarGroupSettingsNotifierProvider)
        .effectiveSettings
        .visibleGroupIds;
    try {
      final usecase = ref.read(getTripEntriesUsecaseProvider);
      final trips = await Future.wait([
        for (final group in groups) usecase.execute(group, year),
      ]);
      if (!ref.mounted || request != _request) return;
      state = CalendarTripSelectionState(
        year: year,
        trips: trips.expand((items) => items).toList(),
      );
    } catch (_) {
      if (!ref.mounted || request != _request) return;
      state = CalendarTripSelectionState(
        year: year,
        error: '旅行を取得できませんでした。再試行してください',
      );
    }
  }
}
