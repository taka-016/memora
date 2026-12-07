import 'package:memora/presentation/notifiers/calendar/calendar_group_settings_notifier.dart';
import 'package:memora/application/services/calendar/japanese_calendar.dart';
import 'package:memora/presentation/features/calendar/calendar_holiday_banner.dart';
import 'package:memora/composition_root/providers/external_calendar_providers.dart';
import 'package:memora/presentation/notifiers/calendar/external_calendar_notifier.dart';
import 'package:memora/presentation/features/calendar/external_calendar_overlay.dart';
import 'package:memora/presentation/features/calendar/external_calendar_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memora/application/dtos/calendar/calendar_event_dto.dart';
import 'package:memora/presentation/features/calendar/calendar_event_details.dart';
import 'package:memora/presentation/features/calendar/calendar_labels_dialog.dart';
import 'package:memora/presentation/notifiers/calendar/multi_group_calendar_notifier.dart';
import 'package:memora/presentation/features/calendar/calendar_swipe_pager.dart';

class CalendarDayEventsSheet extends ConsumerStatefulWidget {
  const CalendarDayEventsSheet({
    super.key,
    required this.date,
    required this.onOpen,
    required this.onAdd,
  });
  final DateTime date;
  final ValueChanged<CalendarEventDto> onOpen;
  final VoidCallback onAdd;

  @override
  ConsumerState<CalendarDayEventsSheet> createState() =>
      _CalendarDayEventsSheetState();
}

class _CalendarDayEventsSheetState
    extends ConsumerState<CalendarDayEventsSheet> {
  static final _firstDay = DateTime.utc(1);
  static final _dayCount =
      DateTime.utc(9999, 12, 31).difference(_firstDay).inDays + 1;
  late final _pageController = PageController(
    initialPage: DateTime.utc(
      widget.date.year,
      widget.date.month,
      widget.date.day,
    ).difference(_firstDay).inDays,
    keepPage: false,
  );

  DateTime _dateForIndex(int index) {
    final date = _firstDay.add(Duration(days: index));
    return DateTime(date.year, date.month, date.day);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final multiGroup = ref.watch(multiGroupCalendarNotifierProvider);
    final state = multiGroup.calendar;
    final externalSupported = ref.watch(externalCalendarSupportedProvider);
    final external = externalSupported
        ? ref.watch(externalCalendarNotifierProvider)
        : null;
    final displayState = external == null
        ? state
        : overlayExternalCalendar(state, external);
    final canEdit =
        !state.isSaving &&
        ref.watch(calendarGroupSettingsNotifierProvider).canUseSettings;
    final sheet = PopScope(
      canPop: !state.isSaving,
      child: FractionallySizedBox(
        heightFactor: 1,
        child: SafeArea(
          top: false,
          child: Stack(
            children: [
              CalendarSwipePager(
                key: const Key('calendar_day_events_pager'),
                controller: _pageController,
                itemCount: _dayCount,
                onPageChanged: (index) => ref
                    .read(multiGroupCalendarNotifierProvider.notifier)
                    .selectDate(_dateForIndex(index)),
                itemBuilder: (context, index) {
                  final date = _dateForIndex(index);
                  final events = displayState.eventsForDay(date);
                  final holiday = JapaneseCalendar.holidayName(date);
                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${calendarDateText(date)}の予定',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ),
                            IconButton(
                              tooltip: '予定一覧を閉じる',
                              onPressed: state.isSaving
                                  ? null
                                  : () => Navigator.pop(context),
                              icon: const Icon(Icons.close),
                            ),
                          ],
                        ),
                      ),
                      if (state.isLoading) const LinearProgressIndicator(),
                      Expanded(
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
                          children: [
                            if (holiday != null)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: CalendarHolidayBanner(name: holiday),
                              ),
                            if (holiday == null &&
                                !state.isLoading &&
                                state.loadError.isEmpty &&
                                events.isEmpty)
                              const Padding(
                                padding: EdgeInsets.all(16),
                                child: Text('この日の予定はありません'),
                              ),
                            if (state.loadError.isNotEmpty)
                              Text(state.loadError),
                            for (final event in events)
                              Builder(
                                builder: (context) {
                                  final scheme = Theme.of(context).colorScheme;
                                  final label = displayState.displayLabels
                                      .where(
                                        (label) =>
                                            label.id == event.labelKey &&
                                            label.groupId == event.groupId,
                                      )
                                      .firstOrNull;
                                  final source = external?.events
                                      .where(
                                        (value) =>
                                            externalEventDisplayId(value) ==
                                                event.id &&
                                            event.groupId.isEmpty,
                                      )
                                      .firstOrNull;
                                  final groupName = multiGroup
                                      .groups[event.groupId]
                                      ?.group
                                      ?.name;
                                  return ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    leading: event.isAllDay
                                        ? Icon(
                                            Icons.circle,
                                            color: label == null
                                                ? null
                                                : calendarLabelColor(
                                                    label.color,
                                                  ),
                                          )
                                        : null,
                                    title: Container(
                                      decoration: BoxDecoration(
                                        color: event.isAllDay && label != null
                                            ? calendarLabelColor(label.color)
                                            : Colors.transparent,
                                        borderRadius: event.isAllDay
                                            ? BorderRadius.circular(3)
                                            : null,
                                        border: event.isAllDay
                                            ? null
                                            : Border(
                                                left: BorderSide(
                                                  color: label == null
                                                      ? scheme.outline
                                                      : calendarLabelColor(
                                                          label.color,
                                                        ),
                                                  width: 3,
                                                ),
                                              ),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 2,
                                      ),
                                      child: Text(
                                        event.title,
                                        style: TextStyle(
                                          color: event.isAllDay && label != null
                                              ? calendarLabelColor(
                                                  label.textColor,
                                                )
                                              : scheme.onSurface,
                                        ),
                                      ),
                                    ),
                                    subtitle: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          (event.source ==
                                                          CalendarEventSource
                                                              .itinerary ||
                                                      event.source ==
                                                          CalendarEventSource
                                                              .trip) &&
                                                  groupName != null
                                              ? '$groupNameの${event.source == CalendarEventSource.trip ? '旅行' : '旅程'}'
                                              : label?.name ?? '色ラベルを確認してください',
                                        ),
                                        Text(calendarPeriodText(event)),
                                      ],
                                    ),
                                    onTap: source != null
                                        ? () => showExternalCalendarEvent(
                                            context,
                                            source,
                                            sourceLabel:
                                                label?.name ?? '色ラベルを確認してください',
                                          )
                                        : canEdit
                                        ? () => widget.onOpen(event)
                                        : null,
                                  );
                                },
                              ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
              Positioned(
                right: 16,
                bottom: 16,
                child: FloatingActionButton(
                  tooltip: 'この日に予定を追加',
                  shape: const CircleBorder(),
                  backgroundColor: Theme.of(context)
                      .colorScheme
                      .primaryContainer
                      .withValues(alpha: .85),
                  onPressed: canEdit ? widget.onAdd : null,
                  child: const Icon(Icons.add),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return Scaffold(backgroundColor: Colors.transparent, body: sheet);
  }
}
