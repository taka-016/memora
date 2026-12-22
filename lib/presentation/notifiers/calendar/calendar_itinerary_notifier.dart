import 'package:memora/application/exceptions/calendar_itinerary_load_exception.dart';
import 'package:memora/composition_root/providers/membership_providers.dart';

import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:memora/application/dtos/calendar/calendar_event_dto.dart';
import 'package:memora/application/models/calendar_event_period.dart';
import 'package:memora/composition_root/providers/app_providers.dart';
import 'package:memora/composition_root/providers/calendar_itinerary_providers.dart';
import 'package:memora/presentation/notifiers/calendar/calendar_state.dart';
import 'package:memora/application/exceptions/calendar_trip_load_exception.dart';

part 'calendar_itinerary_notifier.g.dart';

@riverpod
class CalendarItineraryNotifier extends _$CalendarItineraryNotifier {
  final _months = <DateTime, _MonthItineraries>{};

  @override
  CalendarState build(String groupId) {
    ref.listen(membershipChangesProvider, (_, next) {
      final ids = next.asData?.value;
      if (ids == null) return;
      if (!ids.contains(groupId)) {
        ref.invalidateSelf();
        return;
      }
      unawaited(refreshAll());
    });
    _months.clear();
    ref.onDispose(() {
      for (final month in _months.values) {
        unawaited(month.subscription?.cancel());
      }
      _months.clear();
    });
    return CalendarState(selectedDate: ref.read(appClockProvider).now());
  }

  void selectDate(DateTime day) {
    state = state.copyWith(selectedDate: day);
    for (final month in _displayMonths) {
      unawaited(_loadMonth(month));
    }
    _publish();
  }

  List<DateTime> get _displayMonths => [
    for (var offset = -1; offset <= 1; offset++)
      if (DateTime(state.month.year, state.month.month + offset).year >= 1 &&
          DateTime(state.month.year, state.month.month + offset).year <= 9999)
        DateTime(state.month.year, state.month.month + offset),
  ];

  Future<void> load() async {
    await Future.wait([
      for (final month in _displayMonths) _loadMonth(month, restart: true),
    ]);
  }

  Future<void> refreshAll() async {
    await Future.wait([
      for (final month in _months.keys.toList())
        _loadMonth(month, restart: true),
    ]);
  }

  Future<void> _loadMonth(DateTime month, {bool restart = false}) async {
    final previous = _months[month];
    if (previous != null && !restart) return;
    final entry = _MonthItineraries()..events = previous?.events;
    _months[month] = entry;
    if (previous?.subscription != null) await previous!.subscription!.cancel();
    bool active() => ref.mounted && identical(_months[month], entry);
    void receive(List<CalendarEventDto> events) {
      if (!active()) return;
      entry.events = events;
      entry.waiting = false;
      entry.error = '';
      _publish();
    }

    void failed() {
      if (!active()) return;
      entry.waiting = false;
      entry.error = '旅行または旅程を取得できませんでした。再試行してください';
      _publish();
    }

    try {
      final period = CalendarEventPeriod.forCalendarMonth(month);
      final watch = ref.read(watchCalendarItineraryEventsUsecaseProvider);
      if (watch != null) {
        entry.subscription = watch
            .execute(groupId, period: period)
            .listen(receive, onError: (Object _) => failed());
      } else {
        receive(
          await ref
              .read(getCalendarItineraryEventsUsecaseProvider)
              .execute(groupId, period: period),
        );
      }
    } on CalendarItineraryLoadException catch (error) {
      receive(error.tripEvents);
      failed();
    } on CalendarTripLoadException catch (error) {
      receive(error.itineraryEvents);
      failed();
    } catch (_) {
      failed();
    }
  }

  void _publish() {
    final current = _months[state.month];
    final errors = {
      for (final month in _displayMonths)
        if (_months[month]?.error.isNotEmpty == true) _months[month]!.error,
    };
    state = state.copyWith(
      events: current?.events ?? const [],
      previewEventsByMonth: {
        for (final entry in _months.entries)
          if (entry.value.events != null) entry.key: entry.value.events!,
      },
      isLoading: _displayMonths.any(
        (month) => _months[month]?.waiting ?? false,
      ),
      hasLoadedEvents: current?.events != null,
      loadError: errors.join('\n'),
    );
  }
}

class _MonthItineraries {
  List<CalendarEventDto>? events;
  StreamSubscription<List<CalendarEventDto>>? subscription;
  bool waiting = true;
  String error = '';
}
