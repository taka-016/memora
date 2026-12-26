import 'package:memora/application/usecases/calendar/get_calendar_events_usecase.dart';
import 'package:memora/application/dtos/calendar/calendar_label_dto.dart';
import 'package:memora/application/dtos/group/group_dto.dart';
import 'package:memora/application/services/calendar/japanese_calendar.dart';
import 'package:memora/application/dtos/calendar/calendar_event_dto.dart';
import 'package:memora/application/models/calendar_event_period.dart';
import 'package:memora/application/models/calendar_widget_group_data.dart';
import 'package:memora/application/services/current_user_service.dart';
import 'package:memora/application/services/calendar/calendar_display_labels.dart';
import 'package:memora/application/services/calendar/calendar_recurrence_expander.dart';
import 'package:memora/application/usecases/android_widget/get_calendar_widget_selection_usecase.dart';

class GetAndroidWidgetCalendarCacheUsecase {
  const GetAndroidWidgetCalendarCacheUsecase({
    required this.expander,
    required this.currentUser,
    required this.loadSharedGroup,
    required this.loadSharedItineraries,
  });

  final CalendarRecurrenceExpander expander;
  final CurrentUserService currentUser;
  final Future<CalendarWidgetGroupData> Function(
    String ownerId,
    String groupId,
    List<CalendarEventPeriod> periods, {
    required bool force,
    required bool forceLabels,
  })
  loadSharedGroup;
  final Future<CalendarWidgetGroupData> Function(
    String ownerId,
    String groupId,
    List<CalendarEventPeriod> periods, {
    required bool force,
    required bool forceLabels,
  })
  loadSharedItineraries;
  Future<Map<String, Object?>?> execute(
    List<GroupDto> groups,
    DateTime month, {
    required String ownerId,
    bool force = false,
    bool forceLabels = false,
    Iterable<DateTime> publishedMonths = const [],
  }) async {
    DateTime gridStart(DateTime value) {
      final first = DateTime(value.year, value.month);
      return DateTime(first.year, first.month, 1 - 6);
    }

    DateTime gridEnd(DateTime value) {
      final last = DateTime(value.year, value.month + 1, 0);
      return DateTime(last.year, last.month, last.day + 7);
    }

    final first = DateTime(month.year, month.month);
    final months = {
      first,
      if (publishedMonths.isEmpty) ...[
        DateTime(first.year, first.month - 1),
        DateTime(first.year, first.month + 1),
      ],
      for (final date in publishedMonths) DateTime(date.year, date.month),
    }.toList()..sort();
    final sharedPeriods = [
      for (final value in {
        for (final month in months) ...[
          DateTime(month.year, month.month - 1),
          month,
          DateTime(month.year, month.month + 1),
        ],
      }.toList()..sort())
        if (value.year >= 1 && value.year <= 9999)
          CalendarEventPeriod.forCalendarMonth(value),
    ];
    final occurrencesByPeriod = <CalendarEventPeriod, List<CalendarEventDto>>{};
    var itineraryLoadError = '';
    final displayLabels = <CalendarLabelDto>[];
    final sourceFiles = <String, int>{};
    final observedAt = <CalendarEventPeriod, int>{};
    final selectedPeriod = CalendarEventPeriod.forCalendarMonth(first);
    var synchronized = groups.isNotEmpty || force;
    final visibleIds = <String>[];
    final sortedGroups = groups.toList()..sort((a, b) => a.id.compareTo(b.id));
    for (final group in sortedGroups) {
      final groupId = group.id;
      visibleIds.add(groupId);
      final data = await loadSharedGroup(
        ownerId,
        groupId,
        sharedPeriods,
        force: force,
        forceLabels: forceLabels,
      );
      sourceFiles.addAll(data.sourceFiles);
      final itineraries = await loadSharedItineraries(
        ownerId,
        groupId,
        sharedPeriods,
        force: force,
        forceLabels: false,
      );
      sourceFiles.addAll(itineraries.sourceFiles);
      if (itineraries.loadError.isNotEmpty) {
        itineraryLoadError = itineraries.loadError;
      }
      synchronized &= data.synchronizedPeriods.contains(selectedPeriod);
      for (final entry in data.observedAt.entries) {
        final current = observedAt[entry.key];
        if (current == null || entry.value < current) {
          observedAt[entry.key] = entry.value;
        }
      }
      displayLabels.addAll(
        buildCalendarDisplayLabels(
          group,
          data.labels ?? const [],
          events: data.eventsByPeriod.values
              .expand((events) => events)
              .toList(),
        ),
      );
      for (final MapEntry(key: bounds, value: source)
          in data.eventsByPeriod.entries) {
        (occurrencesByPeriod[bounds] ??= []).addAll(
          itineraries.eventsByPeriod[bounds] ?? const [],
        );
        (occurrencesByPeriod[bounds] ??= []).addAll(
          GetCalendarEventsUsecase.forDisplay(
            source,
            period: bounds,
            expander: expander,
          ),
        );
      }
    }
    for (final occurrences in occurrencesByPeriod.values) {
      occurrences.sort((a, b) {
        if (a.isAllDay != b.isAllDay) return a.isAllDay ? -1 : 1;
        return a.startDateTime.compareTo(b.startDateTime);
      });
    }
    Iterable<CalendarEventDto> eventsOn(DateTime day) {
      final key = CalendarEventPeriod.forCalendarMonth(day);
      return (occurrencesByPeriod[key] ?? const []).where(
        (event) => _onDay(event, day),
      );
    }

    String dayFormat(DateTime date) => date.toIso8601String().substring(0, 10);
    String timeFormat(DateTime date) =>
        '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    Map<String, Object?> item(CalendarEventDto event) {
      final label = displayLabels
          .where((v) => v.id == event.labelKey && v.groupId == event.groupId)
          .firstOrNull;
      return {
        'id': event.id,
        'groupId': event.groupId,
        'source': event.source.name,
        'tripId': event.tripId,
        'itineraryItemId': event.itineraryItemId,
        'startMillis': event.startDateTime.millisecondsSinceEpoch,
        'occurrence': (event.originalStartDateTime ?? event.startDateTime)
            .toIso8601String(),
        'title': event.title,
        'isAllDay': event.isAllDay,
        'isMultiDay': _isMultiDay(event),
        'color': label?.color ?? '#808080',
        'textColor': label?.textColor ?? '#FFFFFF',
        'timeLabel': event.isAllDay
            ? '終日'
            : '${timeFormat(event.displayStart)}–${timeFormat(event.displayEnd)}',
      };
    }

    Map<String, Object?> monthData(DateTime value) {
      final start = gridStart(value);
      final end = gridEnd(value);
      final days = <Map<String, Object?>>[];
      for (
        var day = start;
        day.isBefore(end);
        day = DateTime(day.year, day.month, day.day + 1)
      ) {
        days.add({
          'date': dayFormat(day),
          'holidayName': JapaneseCalendar.holidayName(day),
          'rokuyo': JapaneseCalendar.rokuyo(day),
          'events': eventsOn(day).map(item).toList(),
        });
      }
      final observed =
          observedAt[CalendarEventPeriod.forCalendarMonth(value)] ?? 0;
      return {
        'month': dayFormat(value),
        'days': days,
        'sourceFiles': sourceFiles,
        if (observed > 0)
          'lastUpdatedAt': DateTime.fromMicrosecondsSinceEpoch(observed)
              .toIso8601String(),
      };
    }

    final cachedMonths = {
      for (final value in months) dayFormat(value): monthData(value),
    };
    final deviceOwner = (await currentUser.getCurrentUser())?.id;
    return {
      'itineraryLoadError': itineraryLoadError,
      'cacheScope': CalendarWidgetSelection.encodeScope(ownerId, visibleIds),
      'visibleGroupIds': visibleIds,
      'sourceMode': 'online',
      'synchronized': synchronized && itineraryLoadError.isEmpty,
      'deviceCalendarOwnerId': deviceOwner,
      ...cachedMonths[dayFormat(first)]!,
      'months': cachedMonths,
    };
  }

  bool _isMultiDay(CalendarEventDto event) {
    final start = event.isAllDay ? event.startDateTime : event.displayStart;
    final end = event.isAllDay ? event.endDateTime : event.displayEnd;
    final last = end.isAfter(start)
        ? end.subtract(const Duration(microseconds: 1))
        : end;
    return start.year != last.year ||
        start.month != last.month ||
        start.day != last.day;
  }

  bool _onDay(CalendarEventDto event, DateTime day) {
    if (event.isAllDay) {
      final first = DateTime(
        event.startDateTime.year,
        event.startDateTime.month,
        event.startDateTime.day,
      );
      final last = DateTime(
        event.endDateTime.year,
        event.endDateTime.month,
        event.endDateTime.day,
      );
      return !day.isBefore(first) && day.isBefore(last);
    }
    final first = event.displayStart;
    if (first.isUtc || event.displayEnd.isUtc) {
      return CalendarEventPeriod(
        from: day,
        to: DateTime(day.year, day.month, day.day + 1),
      ).display.includes(event);
    }
    final last = event.displayEnd;
    final end = DateTime(day.year, day.month, day.day + 1);
    return first.isBefore(end) &&
        (last.isAfter(day) || (first == last && !first.isBefore(day)));
  }
}
