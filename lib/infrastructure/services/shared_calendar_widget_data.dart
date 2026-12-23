import 'package:memora/application/exceptions/calendar_itinerary_load_exception.dart';
import 'package:memora/application/dtos/calendar/calendar_event_dto.dart';
import 'package:memora/application/dtos/calendar/calendar_label_dto.dart';
import 'package:memora/application/models/calendar_event_period.dart';
import 'package:memora/application/models/calendar_widget_group_data.dart';
import 'package:memora/infrastructure/services/shared_calendar_cache.dart';
import 'package:memora/application/exceptions/calendar_trip_load_exception.dart';

class SharedCalendarWidgetData {
  const SharedCalendarWidgetData({
    required this.cache,
    required this.currentOwnerId,
    required this.fetchEvents,
    required this.fetchLabels,
    this.preserveOnFailure = false,
  });

  final SharedCalendarCache cache;
  final bool preserveOnFailure;
  final String? Function() currentOwnerId;
  final Future<List<CalendarEventDto>> Function(
    String groupId, {
    required CalendarEventPeriod period,
  })
  fetchEvents;
  final Future<List<CalendarLabelDto>> Function(String groupId) fetchLabels;

  Future<CalendarWidgetGroupData> load(
    String ownerId,
    String groupId,
    List<CalendarEventPeriod> periods, {
    required bool force,
    bool forceLabels = false,
  }) async {
    void checkOwner() {
      if (currentOwnerId() != ownerId) {
        throw StateError('カレンダーの表示対象のアカウントが変わりました');
      }
    }

    checkOwner();
    var snapshot = await cache.loadGroup(ownerId, groupId, periods);
    final fetchedEvents = <CalendarEventPeriod, List<CalendarEventDto>>{};
    final observedTimes = <CalendarEventPeriod, int>{};
    final partialPeriods = <CalendarEventPeriod>{};
    var loadError = '';
    Future<void> fetchMonths(List<CalendarEventPeriod> requested) async {
      requested.sort((a, b) => a.from.compareTo(b.from));
      for (var first = 0; first < requested.length;) {
        var last = first;
        while (last + 1 < requested.length &&
            requested[last].to == requested[last + 1].from) {
          last++;
        }
        final period = CalendarEventPeriod(
          from: requested[first].from,
          to: requested[last].to,
        );
        for (var attempt = 0; ; attempt++) {
          checkOwner();
          final observedAt = DateTime.now().microsecondsSinceEpoch;
          List<CalendarEventDto> events;
          List<CalendarEventDto>? partial;
          try {
            events = await fetchEvents(groupId, period: period);
          } on CalendarTripLoadException catch (error) {
            if (!preserveOnFailure) rethrow;
            loadError = '旅行を取得できませんでした。再度更新してください';
            events = partial = error.itineraryEvents;
          } on CalendarItineraryLoadException catch (error) {
            if (!preserveOnFailure) rethrow;
            loadError = '旅程を取得できませんでした。再度更新してください';
            events = partial = error.tripEvents;
          }
          checkOwner();
          if (partial != null) {
            for (final month in requested.getRange(first, last + 1)) {
              fetchedEvents[month] = partial;
              partialPeriods.add(month);
            }
            break;
          }
          if (await cache.saveEvents(
            ownerId,
            groupId,
            period,
            events,
            observedAt: observedAt,
          )) {
            for (final month in requested.getRange(first, last + 1)) {
              fetchedEvents[month] = events;
              observedTimes[month] = observedAt;
            }
            break;
          }
          if (attempt >= 1) {
            throw StateError('予定の取得中に変更が続いたため再取得できませんでした');
          }
        }
        first = last + 1;
      }
    }

    try {
      await fetchMonths([
        for (final period in periods)
          if (force || !snapshot.eventsByPeriod.containsKey(period)) period,
      ]);
    } catch (_) {
      if (!preserveOnFailure) rethrow;
      checkOwner();
      return CalendarWidgetGroupData(
        eventsByPeriod: snapshot.eventsByPeriod,
        labels: snapshot.labels,
        sourceFiles: snapshot.sourceFiles,
        observedAt: snapshot.observedAt,
        loadError: '旅程を取得できませんでした。再度更新してください',
      );
    }
    final cachedLabels = force || forceLabels ? null : snapshot.labels;
    List<CalendarLabelDto>? fetchedLabels;
    var labelsObservedAt = 0;
    if (cachedLabels == null) {
      checkOwner();
      labelsObservedAt = DateTime.now().microsecondsSinceEpoch;
      fetchedLabels = await fetchLabels(groupId);
      checkOwner();
      await cache.saveLabels(
        ownerId,
        groupId,
        fetchedLabels,
        observedAt: labelsObservedAt,
      );
    }
    if (fetchedEvents.isNotEmpty || fetchedLabels != null) {
      snapshot = await cache.loadGroup(ownerId, groupId, periods);
    }
    checkOwner();
    final eventsByPeriod = <CalendarEventPeriod, List<CalendarEventDto>>{};
    final observedAt = <CalendarEventPeriod, int>{};
    for (final period in periods) {
      final cachedAt = snapshot.observedAt[period] ?? 0;
      final fetchedAt = observedTimes[period] ?? 0;
      final cached = snapshot.eventsByPeriod[period];
      final fetched = fetchedEvents[period];
      if (fetched != null &&
          (partialPeriods.contains(period)
              ? cached == null
              : fetchedAt > cachedAt)) {
        eventsByPeriod[period] = fetched;
        observedAt[period] = fetchedAt;
      } else if (cached != null) {
        eventsByPeriod[period] = cached;
        observedAt[period] = cachedAt;
      } else {
        throw StateError('表示する月の予定を取得できませんでした');
      }
    }
    return CalendarWidgetGroupData(
      eventsByPeriod: eventsByPeriod,
      labels: labelsObservedAt > snapshot.labelsObservedAt
          ? fetchedLabels
          : snapshot.labels,
      observedAt: observedAt,
      sourceFiles: snapshot.sourceFiles,
      synchronizedPeriods: fetchedEvents.keys.toSet().difference(
        partialPeriods,
      ),
      loadError: loadError,
    );
  }
}
