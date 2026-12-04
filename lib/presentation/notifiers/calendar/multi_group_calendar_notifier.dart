import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:memora/composition_root/providers/app_providers.dart';
import 'package:memora/composition_root/providers/calendar_group_settings_providers.dart';
import 'package:memora/presentation/notifiers/calendar/calendar_group_settings_notifier.dart';
import 'package:memora/presentation/notifiers/calendar/calendar_notifier.dart';
import 'package:memora/presentation/notifiers/calendar/calendar_state.dart';
import 'package:memora/presentation/notifiers/calendar/calendar_itinerary_notifier.dart';

part 'multi_group_calendar_notifier.g.dart';

class MultiGroupCalendarState {
  MultiGroupCalendarState({
    required this.calendar,
    Map<String, CalendarState> groups = const {},
  }) : groups = Map.unmodifiable(groups);
  final CalendarState calendar;
  final Map<String, CalendarState> groups;
  Set<String> get failedGroupIds => {
    for (final entry in groups.entries)
      if (entry.value.loadError.isNotEmpty) entry.key,
  };
}

@riverpod
class MultiGroupCalendarNotifier extends _$MultiGroupCalendarNotifier {
  final _subscriptions = <String, ProviderSubscription<CalendarState>>{};
  final _groups = <String, CalendarState>{};
  final _itinerarySubscriptions =
      <String, ProviderSubscription<CalendarState>>{};
  final _itineraries = <String, CalendarState>{};
  late DateTime _date;
  int _generation = 0;
  bool _initialized = false;
  @override
  MultiGroupCalendarState build() {
    ref.watch(calendarSettingsOwnerProvider);
    final generation = ++_generation;
    _initialized = false;
    _subscriptions.clear();
    _groups.clear();
    _itinerarySubscriptions.clear();
    _itineraries.clear();
    final now = ref.read(appClockProvider).now();
    _date = DateTime(now.year, now.month, now.day);
    ref.onDispose(() {
      _generation++;
      for (final subscription in _subscriptions.values) {
        subscription.close();
      }
      _subscriptions.clear();
      _groups.clear();
      for (final subscription in _itinerarySubscriptions.values) {
        subscription.close();
      }
      _itinerarySubscriptions.clear();
      _itineraries.clear();
    });
    ref.listen(
      calendarGroupSettingsNotifierProvider,
      (_, next) => _sync(next.effectiveSettings.visibleGroupIds),
    );
    Future.microtask(() {
      if (ref.mounted && generation == _generation) {
        _sync(
          ref
              .read(calendarGroupSettingsNotifierProvider)
              .effectiveSettings
              .visibleGroupIds,
        );
      }
    });
    return MultiGroupCalendarState(
      calendar: CalendarState(selectedDate: _date),
    );
  }

  void _sync(Set<String> ids) {
    for (final id in _subscriptions.keys.toList()) {
      if (!ids.contains(id)) {
        _subscriptions.remove(id)!.close();
        _groups.remove(id);
        _itinerarySubscriptions.remove(id)?.close();
        _itineraries.remove(id);
      }
    }
    for (final id in ids) {
      if (_subscriptions.containsKey(id)) continue;
      final provider = calendarNotifierProvider(id);
      if (ref.read(provider.exists)) ref.invalidate(provider);
      final generation = _generation;
      _subscriptions[id] = ref.listen(provider, (_, next) {
        if (!ref.mounted ||
            generation != _generation ||
            !_subscriptions.containsKey(id)) {
          return;
        }
        _groups[id] = next;
        _publish();
      });
      ref.read(provider.notifier).selectDate(_date);
      _groups[id] = ref.read(provider);
      unawaited(ref.read(provider.notifier).load());
      final itineraryProvider = calendarItineraryNotifierProvider(id);
      if (ref.read(itineraryProvider.exists)) ref.invalidate(itineraryProvider);
      _itinerarySubscriptions[id] = ref.listen(itineraryProvider, (_, next) {
        if (!ref.mounted ||
            generation != _generation ||
            !_itinerarySubscriptions.containsKey(id)) {
          return;
        }
        _itineraries[id] = next;
        _publish();
      });
      ref.read(itineraryProvider.notifier).selectDate(_date);
      _itineraries[id] = ref.read(itineraryProvider);
    }
    _initialized = true;
    _publish();
  }

  void _publish() {
    final previewMonths = {
      for (final group in _groups.values) ...group.previewEventsByMonth.keys,
      for (final group in _itineraries.values)
        ...group.previewEventsByMonth.keys,
    };
    final errors = [
      for (final entry in _groups.entries)
        if (entry.value.loadError.isNotEmpty)
          '${entry.value.group?.name ?? entry.key}: ${entry.value.loadError}',
      for (final entry in _itineraries.entries)
        if (entry.value.loadError.isNotEmpty)
          '${_groups[entry.key]?.group?.name ?? entry.key}: ${entry.value.loadError}',
    ];
    state = MultiGroupCalendarState(
      groups: {
        for (final entry in _groups.entries)
          entry.key: entry.value.copyWith(
            loadError: [
              entry.value.loadError,
              _itineraries[entry.key]?.loadError ?? '',
            ].where((e) => e.isNotEmpty).join('\n'),
          ),
      },
      calendar: CalendarState(
        selectedDate: _date,
        events: [
          for (final group in [..._groups.values, ..._itineraries.values])
            ...group.events,
        ],
        previewEventsByMonth: {
          for (final month in previewMonths)
            month: [
              for (final group in [..._groups.values, ..._itineraries.values])
                ...group.eventsForMonth(month),
            ],
        },
        labels: [for (final group in _groups.values) ...group.displayLabels],
        isLoading:
            !_initialized ||
            [..._groups.values, ..._itineraries.values].any((g) => g.isLoading),
        isSaving: _groups.values.any((g) => g.isSaving),
        isWatching: _groups.values.every((g) => g.isWatching),
        loadError: errors.join('\n'),
        hasLoadedEvents:
            _initialized && _groups.values.every((g) => g.hasLoadedEvents),
        hasLoadedLabels:
            _initialized && _groups.values.every((g) => g.hasLoadedLabels),
      ),
    );
  }

  void selectDate(DateTime day) {
    _date = DateTime(day.year, day.month, day.day);
    for (final id in _subscriptions.keys.toList()) {
      ref.read(calendarNotifierProvider(id).notifier).selectDate(_date);
      ref
          .read(calendarItineraryNotifierProvider(id).notifier)
          .selectDate(_date);
    }
    _publish();
  }

  Future<void> load() async {
    await Future.wait([
      for (final id in _subscriptions.keys.toList())
        ref.read(calendarNotifierProvider(id).notifier).load(),
      for (final id in _subscriptions.keys.toList())
        ref.read(calendarItineraryNotifierProvider(id).notifier).load(),
    ]);
  }

  void refreshItineraries() {
    for (final id in _itinerarySubscriptions.keys) {
      unawaited(
        ref.read(calendarItineraryNotifierProvider(id).notifier).refreshAll(),
      );
    }
  }

  Future<void> retryFailed() async {
    await Future.wait([
      for (final id in state.failedGroupIds)
        ref.read(calendarNotifierProvider(id).notifier).load(),
      for (final id in state.failedGroupIds)
        ref.read(calendarItineraryNotifierProvider(id).notifier).load(),
    ]);
  }
}
