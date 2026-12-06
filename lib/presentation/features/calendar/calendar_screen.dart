import 'package:memora/presentation/notifiers/member/current_member_notifier.dart';
import 'package:memora/presentation/notifiers/timeline/group_timeline_group_selection_notifier.dart';
import 'package:memora/application/models/calendar_display_settings.dart';
import 'package:memora/presentation/notifiers/calendar/calendar_display_settings_notifier.dart';
import 'package:memora/presentation/features/calendar/calendar_date_color.dart';
import 'package:memora/composition_root/providers/app_providers.dart';
import 'package:memora/presentation/features/calendar/calendar_month_picker_dialog.dart';
import 'package:memora/composition_root/providers/external_calendar_providers.dart';
import 'package:memora/presentation/notifiers/calendar/external_calendar_notifier.dart';
import 'package:memora/presentation/features/calendar/external_calendar_overlay.dart';
import 'package:memora/presentation/features/calendar/external_calendar_widgets.dart';

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memora/application/dtos/calendar/calendar_event_dto.dart';
import 'package:memora/presentation/features/calendar/calendar_event_input_page.dart';
import 'package:memora/presentation/features/calendar/calendar_event_view_page.dart';
import 'package:memora/presentation/notifiers/calendar/calendar_notifier.dart';
import 'package:memora/presentation/notifiers/calendar/multi_group_calendar_notifier.dart';
import 'package:memora/presentation/notifiers/calendar/calendar_group_settings_notifier.dart';
import 'package:memora/presentation/features/calendar/calendar_group_selection_dialog.dart';
import 'package:memora/presentation/features/calendar/calendar_day_events_sheet.dart';
import 'package:memora/presentation/features/calendar/calendar_month_grid.dart';
import 'package:memora/presentation/features/calendar/calendar_itinerary_dialog.dart';
import 'package:memora/presentation/features/trip/trip_edit_modal.dart';
import 'package:memora/presentation/features/trip/trip_entry_mutation_coordinator.dart';
import 'package:memora/composition_root/providers/trip_providers.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({
    super.key,
    this.initialEventGroupId,
    this.initialDate,
    this.initialRequest = 0,
    this.initialEventId,
    this.initialOccurrence,
    this.initialTripId,
    this.initialItineraryItemId,
  });
  final String? initialEventGroupId;
  final DateTime? initialDate;
  final int initialRequest;
  final String? initialEventId;
  final DateTime? initialOccurrence;
  final String? initialTripId;
  final String? initialItineraryItemId;
  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  String? _pendingInitialEventId;
  int _initialRequestVersion = 0;
  bool _loadingInitialExternal = false;
  bool _pendingItinerary = false;
  bool _pendingTrip = false;

  @override
  void initState() {
    super.initState();
    _initializeRequest();
  }

  void _initializeRequest() {
    final version = ++_initialRequestVersion;
    _pendingInitialEventId = null;
    Future.microtask(() {
      if (!mounted || version != _initialRequestVersion) return;
      final notifier = ref.read(multiGroupCalendarNotifierProvider.notifier);
      if (widget.initialDate != null) {
        notifier.selectDate(widget.initialDate!);
      }
      _pendingInitialEventId = widget.initialEventId;
      _pendingItinerary =
          widget.initialTripId != null && widget.initialItineraryItemId != null;
      _pendingTrip =
          widget.initialTripId != null && widget.initialItineraryItemId == null;
      _loadingInitialExternal = true;
      _openInitialRequest();
      unawaited(_loadExternal());
    });
  }

  Future<void> _loadExternal() async {
    final version = _initialRequestVersion;
    try {
      if (!ref.read(externalCalendarSupportedProvider)) return;
      final external = ref.read(externalCalendarNotifierProvider.notifier);
      final date = ref
          .read(multiGroupCalendarNotifierProvider)
          .calendar
          .selectedDate;
      await external.setPeriod(date);
      if (mounted) await external.initialize();
    } finally {
      if (mounted && version == _initialRequestVersion) {
        _loadingInitialExternal = false;
        _openInitialRequest();
      }
    }
  }

  @override
  void didUpdateWidget(covariant CalendarScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialEventGroupId != widget.initialEventGroupId ||
        oldWidget.initialDate != widget.initialDate ||
        oldWidget.initialEventId != widget.initialEventId ||
        oldWidget.initialTripId != widget.initialTripId ||
        oldWidget.initialItineraryItemId != widget.initialItineraryItemId ||
        oldWidget.initialOccurrence != widget.initialOccurrence ||
        oldWidget.initialRequest != widget.initialRequest) {
      _initializeRequest();
    }
  }

  void _moveMonth(int offset) {
    final provider = multiGroupCalendarNotifierProvider;
    final month = ref.read(provider).calendar.month;
    if ((offset < 0 && month.year == 1 && month.month == 1) ||
        (offset > 0 && month.year == 9999 && month.month == 12)) {
      return;
    }
    ref
        .read(provider.notifier)
        .selectDate(DateTime(month.year, month.month + offset));
  }

  Future<void> _selectMonth() async {
    final provider = multiGroupCalendarNotifierProvider;
    final month = await showDialog<DateTime>(
      context: context,
      builder: (_) =>
          CalendarMonthPickerDialog(month: ref.read(provider).calendar.month),
    );
    if (!mounted || month == null) return;
    ref.read(provider.notifier).selectDate(month);
  }

  Future<void> _openEvent({
    CalendarEventDto? event,
    bool showListOnDelete = false,
  }) async {
    final provider = multiGroupCalendarNotifierProvider;
    if (!mounted) return;
    final date = ref.read(provider).calendar.selectedDate;
    if (event?.source == CalendarEventSource.itinerary) {
      await showCalendarItineraryDialog(
        context,
        groupId: event!.groupId,
        tripId: event.tripId,
        itemId: event.itineraryItemId,
        date: date,
      );
      return;
    }
    if (event?.source == CalendarEventSource.trip) {
      await _openTrip(event!.groupId, event.tripId);
      return;
    }
    final series = event?.originalStartDateTime == null
        ? null
        : ref
              .read(calendarNotifierProvider(event!.groupId).notifier)
              .seriesForEvent(event.id);
    final result = await Navigator.of(context, rootNavigator: true)
        .push<CalendarEventDeleted>(
          MaterialPageRoute(
            builder: (context) => event == null
                ? CalendarEventInputPage(date: date)
                : CalendarEventViewPage(
                    date: date,
                    event: event,
                    series: series,
                  ),
          ),
        );
    if (mounted && result != null && showListOnDelete) {
      await _showDayEvents(date);
    }
  }

  Future<void> _openTrip(String groupId, String tripId) async {
    try {
      final trip = await ref
          .read(getTripEntryByIdUsecaseProvider)
          .execute(tripId);
      if (!mounted) return;
      final group = ref
          .read(calendarGroupSettingsNotifierProvider)
          .groups
          .where((item) => item.id == groupId)
          .firstOrNull;
      if (trip == null || group == null || trip.groupId != groupId) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('指定された旅行が見つかりませんでした')));
        return;
      }
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => TripEditModal(
          groupId: group.id,
          groupMembers: group.members,
          tripEntry: trip,
          year: trip.year,
          onSave: (updated) async {
            await ref
                .read(tripEntryMutationCoordinatorProvider)
                .updateTripEntry(updated);
            return true;
          },
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('旅行の詳細を取得できませんでした。再試行してください')),
        );
      }
    }
  }

  Future<void> _selectDay(DateTime date) async {
    final provider = multiGroupCalendarNotifierProvider;
    final state = ref.read(provider).calendar;
    if (state.selectedDate != date) {
      ref.read(provider.notifier).selectDate(date);
      return;
    }
    await _showDayEvents(date);
  }

  Future<void> _showDayEvents(DateTime date) async {
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => CalendarDayEventsSheet(
        date: date,
        onOpen: (event) => _openEvent(event: event),
        onAdd: _openEvent,
      ),
    );
  }

  void _openInitialRequest() {
    final settings = ref.read(calendarGroupSettingsNotifierProvider);
    if (!settings.canUseSettings) return;
    if (_pendingItinerary) {
      _pendingItinerary = false;
      final groupId = widget.initialEventGroupId;
      final version = _initialRequestVersion;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || version != _initialRequestVersion) return;
        if (groupId == null ||
            !settings.effectiveSettings.visibleGroupIds.contains(groupId)) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('指定された旅程のグループは非表示か利用できません')),
          );
          return;
        }
        unawaited(
          showCalendarItineraryDialog(
            context,
            groupId: groupId,
            tripId: widget.initialTripId!,
            itemId: widget.initialItineraryItemId!,
            date: ref
                .read(multiGroupCalendarNotifierProvider)
                .calendar
                .selectedDate,
          ),
        );
      });
      WidgetsBinding.instance.ensureVisualUpdate();
      return;
    }
    if (_pendingTrip) {
      _pendingTrip = false;
      final groupId = widget.initialEventGroupId;
      final version = _initialRequestVersion;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || version != _initialRequestVersion) return;
        if (groupId == null ||
            !settings.effectiveSettings.visibleGroupIds.contains(groupId)) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('指定された旅行のグループは非表示か利用できません')),
          );
          return;
        }
        unawaited(_openTrip(groupId, widget.initialTripId!));
      });
      WidgetsBinding.instance.ensureVisualUpdate();
      return;
    }
    final next = ref.read(multiGroupCalendarNotifierProvider).calendar;
    if (_pendingInitialEventId == null || next.isSaving) {
      return;
    }
    final eventId = _pendingInitialEventId;
    final deviceRequest = eventId?.startsWith('device:') == true;
    final targetGroupId = widget.initialEventGroupId;
    if (eventId != null &&
        !deviceRequest &&
        targetGroupId != null &&
        settings.groups.any((group) => group.id == targetGroupId) &&
        !settings.effectiveSettings.visibleGroupIds.contains(targetGroupId)) {
      _pendingInitialEventId = null;
      final version = _initialRequestVersion;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || version != _initialRequestVersion) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('指定された予定のグループは非表示です。表示対象を設定から変更できます')),
        );
      });
      WidgetsBinding.instance.ensureVisualUpdate();
      return;
    }
    if (eventId != null && !deviceRequest) {
      final groups = ref.read(multiGroupCalendarNotifierProvider).groups;
      final ids = settings.effectiveSettings.visibleGroupIds;
      final targetId =
          widget.initialEventGroupId ??
          next.events
              .where((event) => event.id == eventId)
              .firstOrNull
              ?.groupId;
      if (targetId != null) {
        final target = groups[targetId];
        if (target == null && ids.contains(targetId)) return;
        if (target != null && !target.hasLoadedEvents) return;
      } else if (groups.length < ids.length ||
          groups.values.any((group) => !group.hasLoadedEvents)) {
        return;
      }
    }
    final external =
        deviceRequest && ref.read(externalCalendarSupportedProvider)
        ? ref.read(externalCalendarNotifierProvider)
        : null;
    if (deviceRequest &&
        (_loadingInitialExternal ||
            external?.isLoading == true ||
            external?.isBusy == true)) {
      return;
    }
    final source = external?.events
        .where((event) => 'device:${event.calendarId}:${event.id}' == eventId)
        .firstOrNull;
    final occurrence = widget.initialOccurrence;
    final event = eventId == null
        ? null
        : next.events.where((event) {
            return event.source == CalendarEventSource.calendar &&
                event.id == eventId &&
                (widget.initialEventGroupId == null ||
                    event.groupId == widget.initialEventGroupId) &&
                (event.originalStartDateTime == null ||
                    occurrence == null ||
                    event.originalStartDateTime!.isAtSameMomentAs(occurrence));
          }).firstOrNull;
    _pendingInitialEventId = null;
    final version = _initialRequestVersion;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || version != _initialRequestVersion) return;
      if (eventId != null && event == null && source == null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('指定された予定が見つかりませんでした')));
        return;
      }
      if (source != null) {
        final display = overlayExternalCalendar(next, external!);
        final labelId = display.events
            .firstWhere((event) => event.id == externalEventDisplayId(source))
            .labelId;
        final label = display.labels.firstWhere((label) => label.id == labelId);
        unawaited(
          showExternalCalendarEvent(context, source, sourceLabel: label.name),
        );
      } else {
        unawaited(_openEvent(event: event, showListOnDelete: true));
      }
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  Widget build(BuildContext context) {
    final provider = multiGroupCalendarNotifierProvider;
    final state = ref.watch(provider).calendar;
    final notifier = ref.read(provider.notifier);
    final externalSupported = ref.watch(externalCalendarSupportedProvider);
    final external = externalSupported
        ? ref.watch(externalCalendarNotifierProvider)
        : null;
    final displayState = external == null
        ? state
        : overlayExternalCalendar(state, external);
    ref.listen(provider.select((value) => value.calendar.month), (_, month) {
      if (externalSupported) {
        unawaited(
          ref.read(externalCalendarNotifierProvider.notifier).setPeriod(month),
        );
      }
    });
    ref.listen(provider, (_, _) => _openInitialRequest());
    ref.listen(
      calendarGroupSettingsNotifierProvider,
      (_, _) => _openInitialRequest(),
    );
    if (externalSupported) {
      ref.listen(
        externalCalendarNotifierProvider,
        (_, _) => _openInitialRequest(),
      );
    }
    final settings =
        ref.watch(calendarDisplaySettingsNotifierProvider).value?.settings ??
        const CalendarDisplaySettings();
    final month = state.month;
    final groupSettings = ref.watch(calendarGroupSettingsNotifierProvider);
    final canEdit = !state.isSaving && groupSettings.canUseSettings;
    return PopScope(
      canPop: !state.isSaving,
      child: SafeArea(
        child: Stack(
          key: const Key('calendar_screen'),
          children: [
            Positioned.fill(
              bottom: 48,
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'カレンダー',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      if (!state.isWatching)
                        IconButton(
                          tooltip: '再読み込み',
                          onPressed: state.isLoading || state.isSaving
                              ? null
                              : notifier.load,
                          icon: const Icon(Icons.refresh),
                        ),
                      if (externalSupported)
                        IconButton(
                          tooltip: '端末カレンダー連携',
                          icon: const Icon(Icons.calendar_month_outlined),
                          onPressed: () => showDialog<void>(
                            context: context,
                            builder: (_) =>
                                const ExternalCalendarSettingsDialog(),
                          ),
                        ),
                      IconButton(
                        tooltip: '表示グループの選択',
                        onPressed: !groupSettings.canUseSettings
                            ? null
                            : () => showDialog<void>(
                                context: context,
                                builder: (_) =>
                                    const CalendarGroupSelectionDialog(),
                              ),
                        icon: const Icon(Icons.groups_outlined),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        tooltip: '前の月',
                        onPressed: month.year == 1 && month.month == 1
                            ? null
                            : () => _moveMonth(-1),
                        icon: const Icon(Icons.chevron_left),
                      ),
                      TextButton(
                        onPressed: () => notifier.selectDate(
                          ref.read(appClockProvider).now(),
                        ),
                        child: const Text('今日'),
                      ),
                      Expanded(
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: TextButton(
                              onPressed: _selectMonth,
                              child: Text(
                                '${month.year}年${month.month}月',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 64),
                      IconButton(
                        tooltip: '次の月',
                        onPressed: month.year == 9999 && month.month == 12
                            ? null
                            : () => _moveMonth(1),
                        icon: const Icon(Icons.chevron_right),
                      ),
                    ],
                  ),
                  if (!groupSettings.groupsReady)
                    TextButton(
                      onPressed: () {
                        final member = ref
                            .read(currentMemberNotifierProvider)
                            .member;
                        if (member != null) {
                          ref
                              .read(
                                groupTimelineGroupSelectionNotifierProvider
                                    .notifier,
                              )
                              .load(member);
                        }
                      },
                      child: const Text('所属グループを再取得'),
                    ),
                  if (groupSettings.loadFailed)
                    TextButton(
                      onPressed: () => ref
                          .read(calendarGroupSettingsNotifierProvider.notifier)
                          .reload(),
                      child: Text(groupSettings.error),
                    ),
                  if (groupSettings.effectiveSettings.visibleGroupIds.isEmpty)
                    TextButton(
                      onPressed: !groupSettings.canUseSettings
                          ? null
                          : () => showDialog<void>(
                              context: context,
                              builder: (_) =>
                                  const CalendarGroupSelectionDialog(),
                            ),
                      child: const Text('表示するグループを選択してください'),
                    ),
                  if (state.isLoading) const LinearProgressIndicator(),
                  if (state.loadError.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        children: [
                          Expanded(child: Text(state.loadError)),
                          TextButton(
                            onPressed: state.isLoading || state.isSaving
                                ? null
                                : notifier.load,
                            child: const Text('再試行'),
                          ),
                        ],
                      ),
                    ),
                  Row(
                    children: [
                      for (final day in settings.weekStart.dayNames)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Center(
                              child: Text(
                                day,
                                style: TextStyle(
                                  color: day == '日'
                                      ? calendarWeekdayColor(
                                          DateTime.sunday,
                                          Theme.of(context).brightness,
                                        )
                                      : day == '土'
                                      ? calendarWeekdayColor(
                                          DateTime.saturday,
                                          Theme.of(context).brightness,
                                        )
                                      : null,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  Expanded(
                    child: CalendarMonthGrid(
                      state: displayState,
                      settings: settings,
                      onSelectDay: (date) => _selectDay(date),
                      onMoveMonth: _moveMonth,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              right: 16,
              bottom: 16,
              child: FloatingActionButton(
                tooltip: '予定を追加',
                shape: const CircleBorder(),
                backgroundColor: Theme.of(context).colorScheme.primaryContainer
                    .withValues(alpha: .85),
                onPressed: canEdit ? _openEvent : null,
                child: const Icon(Icons.add),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
