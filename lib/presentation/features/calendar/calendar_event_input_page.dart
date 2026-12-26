import 'package:memora/presentation/shared/inputs/time_zone_selector.dart';
import 'package:memora/application/dtos/calendar/calendar_label_dto.dart';
import 'package:memora/presentation/features/trip/trip_edit_modal.dart';
import 'package:memora/presentation/shared/inputs/date_time_input_row.dart';
import 'package:memora/presentation/features/trip/trip_entry_mutation_coordinator.dart';
import 'package:memora/application/dtos/calendar/calendar_event_draft_dto.dart';
import 'package:memora/presentation/features/calendar/calendar_event_details.dart';
import 'package:memora/presentation/shared/dialogs/edit_discard_confirm_dialog.dart';
import 'package:memora/presentation/notifiers/calendar/calendar_mutation_coordinator.dart';

import 'dart:async';

import 'package:memora/presentation/notifiers/calendar/calendar_state.dart';
import 'package:memora/presentation/notifiers/calendar/calendar_group_settings_notifier.dart';
import 'package:memora/presentation/notifiers/calendar/calendar_event_input_notifier.dart';
import 'package:memora/composition_root/providers/url_launcher_provider.dart';
import 'package:memora/presentation/features/calendar/calendar_location_field.dart';
import 'package:memora/presentation/shared/dialogs/edit_discard_scope.dart';
import 'package:memora/presentation/features/calendar/calendar_notification_editor.dart';
import 'package:memora/presentation/notifiers/calendar/calendar_notification_preferences_notifier.dart';
import 'package:memora/presentation/helpers/date_picker_helper.dart';
import 'package:memora/application/services/calendar/calendar_event_input_period.dart';
import 'package:memora/application/services/calendar/calendar_recurrence_settings.dart';
import 'package:memora/application/usecases/calendar/change_calendar_recurrence_usecase.dart';
import 'package:memora/application/exceptions/application_validation_exception.dart';
import 'package:memora/composition_root/providers/calendar_providers.dart';
import 'package:memora/presentation/features/calendar/calendar_recurrence_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memora/application/dtos/calendar/calendar_event_dto.dart';
import 'package:memora/presentation/notifiers/calendar/calendar_preferences_notifier.dart';

sealed class CalendarEventEditResult {
  const CalendarEventEditResult();
}

class CalendarEventSaved extends CalendarEventEditResult {
  const CalendarEventSaved(this.id, this.start, {this.label});

  final String? id;
  final DateTime start;
  final CalendarLabelDto? label;
}

class CalendarEventDeleted extends CalendarEventEditResult {
  const CalendarEventDeleted();
}

class CalendarEventInputPage extends ConsumerStatefulWidget {
  const CalendarEventInputPage({
    super.key,
    required this.date,
    this.event,
    this.series,
    this.onSaved,
    this.onCancelled,
    this.initialDraft,
  }) : _duplicateSource = null;

  const CalendarEventInputPage.duplicate({
    super.key,
    required this.date,
    required CalendarEventDto source,
  }) : _duplicateSource = source,
       event = null,
       series = null,
       onSaved = null,
       initialDraft = null,
       onCancelled = null;

  final ValueChanged<DateTime>? onSaved;
  final VoidCallback? onCancelled;
  final DateTime date;
  final CalendarEventDto? event;
  final CalendarEventDto? series;
  final CalendarEventDraftDto? initialDraft;
  final CalendarEventDto? _duplicateSource;

  @override
  ConsumerState<CalendarEventInputPage> createState() =>
      _CalendarEventInputPageState();
}

class _CalendarEventInputPageState
    extends ConsumerState<CalendarEventInputPage> {
  final Object _session = Object();
  String? _groupId;
  bool _saving = false;
  final _form = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _url;
  late final TextEditingController _memo;
  late final TextEditingController _locationName;
  double? _latitude;
  double? _longitude;
  late DateTime _start;
  late DateTime _end;
  late bool _hasStartDate = widget._duplicateSource == null;
  late bool _hasEndDate = widget._duplicateSource == null;
  late bool _hasStartTime =
      widget._duplicateSource == null &&
      (widget.initialDraft == null || widget.initialDraft!.start != null);
  late bool _hasEndTime =
      widget._duplicateSource == null &&
      (widget.initialDraft == null || widget.initialDraft!.end != null);
  late bool _allDay;
  String? _labelId;
  String _error = '';
  List<int>? _notifications;
  late CalendarRecurrenceSettings _recurrence;
  bool _recurrenceEdited = false;
  String? _selectedZone;
  String? _endZone;
  String? get _deviceZone => ref.read(deviceTimeZoneProvider).value;
  String? get _startZone => _selectedZone ?? _deviceZone;
  String? get _effectiveEndZone =>
      _endZone ??
      widget.event?.timeZone ??
      widget._duplicateSource?.timeZone ??
      _deviceZone;
  late final Object _initialValues;
  List<int>? _initialNotifications;

  Object get _editValues => (
    _groupId,
    _title.text,
    _url.text,
    _memo.text,
    _locationName.text,
    _latitude,
    _longitude,
    _start,
    _end,
    _hasStartDate,
    _hasEndDate,
    _hasStartTime,
    _hasEndTime,
    _allDay,
    _labelId,
    _selectedZone,
    _endZone,
    _recurrence.frequency,
    _recurrence.interval,
    (_recurrence.weekdays.toList()..sort()).join(','),
    _recurrence.monthDay,
    _recurrence.ordinal,
    _recurrence.count,
    _recurrence.until == null
        ? null
        : DateTime(
            _recurrence.until!.year,
            _recurrence.until!.month,
            _recurrence.until!.day,
          ),
  );

  @override
  void initState() {
    super.initState();
    final event = widget.event;
    final source = event ?? widget._duplicateSource;
    final draft = widget.initialDraft;
    _groupId =
        source?.groupId ??
        ref
            .read(calendarGroupSettingsNotifierProvider)
            .effectiveSettings
            .defaultGroupId;
    Future.microtask(() {
      if (mounted) {
        unawaited(
          ref
              .read(calendarEventInputNotifierProvider(_session).notifier)
              .selectGroup(_groupId, original: source),
        );
      }
    });
    _notifications = source?.notificationMinutesBefore;
    _initialNotifications = _notifications == null
        ? null
        : List.of(_notifications!);
    _title = TextEditingController(text: source?.title ?? draft?.title ?? '');
    _url = TextEditingController(text: source?.url ?? '');
    _memo = TextEditingController(text: source?.memo ?? draft?.memo ?? '');
    _locationName = TextEditingController(
      text: source?.locationName ?? draft?.locationName ?? '',
    );
    _latitude = source?.latitude;
    _longitude = source?.longitude;
    _allDay = source?.isAllDay ?? draft?.isAllDay ?? true;
    _start = event == null
        ? widget.date
        : _allDay
        ? DateTime(
            event.startDateTime.year,
            event.startDateTime.month,
            event.startDateTime.day,
          )
        : event.startDateTime.toLocal();
    _end = event == null
        ? widget.date
        : _allDay
        ? DateTime(
            event.endDateTime.year,
            event.endDateTime.month,
            event.endDateTime.day - 1,
          )
        : event.endDateTime.toLocal();
    if (event == null && draft != null) {
      final start = draft.start ?? widget.date;
      final end = draft.end;
      _start = _allDay
          ? DateTime(start.year, start.month, start.day)
          : start.toLocal();
      _end = end == null
          ? _start
          : _allDay
          ? DateTime(end.year, end.month, end.day - 1)
          : end.toLocal();
    }
    _selectedZone = source?.timeZone;
    _endZone = source?.endTimeZone;
    final expander = ref.read(calendarRecurrenceExpanderProvider);
    if (event != null &&
        !event.isAllDay &&
        (_selectedZone != null || _endZone != null)) {
      _start = _wallTime(event.displayStart);
      _end = _wallTime(event.displayEnd);
    }
    _recurrence = CalendarRecurrenceSettings.fromRule(
      source?.recurrenceRule,
      _start,
      zone: source?.timeZone,
      expander: expander,
    );
    _labelId = source?.labelKey ?? 'group:';
    _initialValues = _editValues;
  }

  @override
  void dispose() {
    _title.dispose();
    _url.dispose();
    _memo.dispose();
    _locationName.dispose();
    super.dispose();
  }

  static DateTime _wallTime(DateTime value) => DateTime.utc(
    value.year,
    value.month,
    value.day,
    value.hour,
    value.minute,
    value.second,
    value.millisecond,
    value.microsecond,
  );

  void _changeZone(bool start, String zone) {
    if (start) {
      _selectedZone = zone;
    } else {
      _endZone = zone;
    }
    if (!_start.isUtc) {
      _start = _wallTime(_start);
      _end = _wallTime(_end);
    }
  }

  Future<void> _pick(bool start, bool time) async {
    final current = start ? _start : _end;
    final wallTime = _start.isUtc ? DateTime.utc : DateTime.new;
    DateTime? result;
    if (time) {
      final picked = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(current),
        helpText: start ? '開始時刻' : '終了時刻',
        cancelText: 'キャンセル',
        confirmText: '決定',
      );
      if (picked != null) {
        result = wallTime(
          current.year,
          current.month,
          current.day,
          picked.hour,
          picked.minute,
        );
      }
    } else {
      final picked = await DatePickerHelper.showCustomDatePicker(
        context,
        initialDate: DateTime(current.year, current.month, current.day),
        firstDate: DateTime(1),
        lastDate: DateTime(9999, 12, 31),
      );
      if (picked != null) {
        result = wallTime(
          picked.year,
          picked.month,
          picked.day,
          current.hour,
          current.minute,
        );
      }
    }
    if (!mounted || result == null) return;
    final next = result;
    setState(() {
      if (start) {
        if (!time) {
          if (widget._duplicateSource == null) {
            _end = CalendarEventInputPeriod(
              start: _start,
              end: _end,
            ).moveStartTo(next).end;
          }
          if (_recurrence.frequency != null &&
              (widget._duplicateSource == null || _recurrenceEdited) &&
              (next.year != _start.year ||
                  next.month != _start.month ||
                  next.day != _start.day)) {
            _recurrence = _recurrence.alignedTo(next, previous: _start);
            _recurrenceEdited = true;
          }
          _hasStartDate = true;
        }
        _start = next;
        if (time) {
          _hasStartTime = true;
          if (widget._duplicateSource == null) {
            final minutes = ref
                .read(calendarPreferencesNotifierProvider)
                .value!
                .minutes;
            try {
              _end = CalendarEventInputPeriod.defaultEnd(
                start: _start,
                duration: Duration(minutes: minutes),
                timeZone: _startZone,
                endTimeZone: _effectiveEndZone,
                expander: ref.read(calendarRecurrenceExpanderProvider),
              );
              _error = '';
            } on ApplicationValidationException catch (error) {
              _error = error.message;
            }
          }
        }
      } else {
        _end = next;
        if (time) {
          _hasEndTime = true;
        } else {
          _hasEndDate = true;
        }
      }
    });
  }

  String _dateLabel(bool start) {
    final label = start ? '開始日' : '終了日';
    final hasDate = start ? _hasStartDate : _hasEndDate;
    if (!hasDate) return label;
    return '$label: ${calendarDateText(start ? _start : _end)}';
  }

  String _timeLabel(bool start) {
    final hasTime = start ? _hasStartTime : _hasEndTime;
    if (!hasTime) return start ? '開始時刻を選択' : '終了時刻を選択';
    return calendarTimeText(start ? _start : _end);
  }

  Future<void> _openUrl() async {
    setState(() => _error = '');
    final error = await openCalendarEventUrl(
      _url.text,
      ref.read(openUrlProvider),
    );
    if (error != null && mounted) setState(() => _error = error);
  }

  bool get _isDirty =>
      _editValues != _initialValues ||
      (_notifications ?? []).join(',') !=
          (_initialNotifications ?? []).join(',');
  bool _confirmingClose = false;

  Future<void> _addTrip() async {
    final groups = ref.read(calendarGroupSettingsNotifierProvider);
    final group = groups.groups
        .where((item) => item.id == _groupId)
        .firstOrNull;
    if (group == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('旅行の保存先グループを選択してください')));
      return;
    }
    var saved = false;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => TripEditModal(
        groupId: group.id,
        groupMembers: group.members,
        year: widget.date.year,
        initialDate: DateTime(
          widget.date.year,
          widget.date.month,
          widget.date.day,
        ),
        onSave: (trip) async {
          await ref
              .read(tripEntryMutationCoordinatorProvider)
              .createTripEntry(trip);
          saved = true;
          return true;
        },
      ),
    );
    if (!mounted || !saved) return;
    if (widget.onSaved != null) {
      widget.onSaved!(widget.date);
    } else {
      Navigator.pop(context);
    }
  }

  Future<void> _close() async {
    if (_saving || _confirmingClose) return;
    if (widget.onCancelled == null) {
      await Navigator.maybePop(context);
      return;
    }
    await _confirmClose(widget.onCancelled!);
  }

  Future<void> _confirmClose(VoidCallback onConfirmed) async {
    if (_saving || _confirmingClose) return;
    _confirmingClose = true;
    try {
      if (_isDirty && !await EditDiscardConfirmDialog.show(context)) return;
      if (mounted && !_saving) onConfirmed();
    } finally {
      _confirmingClose = false;
    }
  }

  Widget _withDiscardScope(Widget child) => widget.onCancelled == null
      ? EditDiscardScope(isSaving: _saving, isDirty: _isDirty, child: child)
      : PopScope<Object?>(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) unawaited(_close());
          },
          child: child,
        );

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    if (_saving || _groupId == null) return;
    if (!_hasStartDate || !_hasEndDate) {
      setState(() => _error = '開始日と終了日を選択してください');
      return;
    }
    if (!_allDay && (!_hasStartTime || !_hasEndTime)) {
      setState(() => _error = '開始時刻と終了時刻を選択してください');
      return;
    }
    final moving = widget.event != null && widget.event!.groupId != _groupId;
    final recurring = widget.event?.originalStartDateTime != null;
    final scope = recurring && !moving ? await _chooseScope(false) : null;
    if (!mounted || recurring && !moving && scope == null) return;
    final groups = ref.read(calendarGroupSettingsNotifierProvider);
    if (!groups.groupsReady || !groups.groups.any((g) => g.id == _groupId)) {
      return;
    }
    final hidden = !groups.effectiveSettings.visibleGroupIds.contains(_groupId);
    if (moving || hidden) {
      final target = groups.groups.firstWhere((g) => g.id == _groupId);
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('保存先の確認'),
          content: Text(
            [
              '「${target.name}」のメンバーと予定を共有します。',
              if (moving && widget.event!.recurrenceRule != null)
                '系列全体を移動し、ラベルを変更先の「グループの予定」に戻します。繰り返し条件・日時・取消情報は保持します。',
              if (hidden) 'このグループは非表示のため、保存した予定は表示から外れます。',
            ].join('\n'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('キャンセル'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('保存する'),
            ),
          ],
        ),
      );
      if (!mounted || confirmed != true) return;
    }
    if (scope != CalendarChangeScope.only &&
        _recurrence.until != null &&
        DateTime(
          _recurrence.until!.year,
          _recurrence.until!.month,
          _recurrence.until!.day,
        ).isBefore(DateTime(_start.year, _start.month, _start.day))) {
      setState(() => _error = '繰り返しの終了日は開始日以降にしてください');
      return;
    }
    setState(() {
      _saving = true;
      _error = '';
    });
    try {
      if (widget.event == null) {
        await ref
            .read(calendarEventInputNotifierProvider(_session).notifier)
            .validateForSave();
        if (!mounted) return;
      }
      final expander = ref.read(calendarRecurrenceExpanderProvider);
      final series = recurring ? widget.series : null;
      final inputZone = _startZone;
      if (!_allDay && _recurrence.frequency != null && inputZone == null) {
        throw const ApplicationValidationException('開始タイムゾーンを選択してください');
      }
      final rule = _recurrence.toEventInputRule(
        start: _start,
        allDay: _allDay,
        zone: inputZone ?? 'UTC',
        expander: expander,
        event: widget.event,
        series: widget.series,
        recurrenceEdited: _recurrenceEdited,
        occurrenceOnly: scope == CalendarChangeScope.only,
      );
      final (:start, :end) = CalendarEventInputPeriod(start: _start, end: _end)
          .toStorage(
            allDay: _allDay,
            timeZone: inputZone,
            endTimeZone: _effectiveEndZone,
            expander: expander,
          );
      if (_allDay ? !end.isAfter(start) : end.isBefore(start)) {
        setState(() => _error = '終了日時は開始日時以降にしてください');
        return;
      }
      final input = CalendarEventDto(
        version: widget.event?.version,
        id: widget.event?.id ?? '',
        groupId: _groupId!,
        labelId:
            _labelId!.startsWith('group:') || _labelId!.startsWith('member:')
            ? ''
            : _labelId!,
        labelType: _labelId == 'group:'
            ? 'group'
            : _labelId!.startsWith('member:')
            ? 'member'
            : 'custom',
        memberId: _labelId!.startsWith('member:') ? _labelId!.substring(7) : '',
        title: _title.text.trim(),
        url: _url.text.trim(),
        memo: _memo.text,
        locationName: _locationName.text.trim(),
        latitude: _latitude,
        longitude: _longitude,
        startDateTime: start,
        endDateTime: end,
        isAllDay: _allDay,
        notificationMinutesBefore: _notifications ?? [],
        recurrenceRule: rule,
        timeZone: _allDay ? null : inputZone,
        endTimeZone: _allDay ? null : _effectiveEndZone,
      );
      final label = ref
          .read(calendarEventInputNotifierProvider(_session))
          .displayLabels
          .where((label) => label.id == input.labelKey)
          .firstOrNull;
      final savedId = await ref
          .read(calendarMutationCoordinatorProvider)
          .save(
            input,
            expected: widget.event,
            expectedSeries: series,
            scope: scope,
          );
      if (mounted) {
        if (widget.onSaved != null) {
          widget.onSaved!(_start);
        } else {
          final result = widget.event == null
              ? null
              : CalendarEventSaved(
                  savedId,
                  moving && recurring ? widget.event!.startDateTime : start,
                  label: label,
                );
          Navigator.of(context).pop(result);
        }
      }
    } on ApplicationValidationException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) setState(() => _error = '保存できませんでした。再読み込みしてから再試行してください');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<CalendarChangeScope?> _chooseScope(bool deleting) async {
    var scope = CalendarChangeScope.only;
    return showDialog<CalendarChangeScope>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) {
          return AlertDialog(
            title: Text(deleting ? '予定を削除' : '予定の変更範囲'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  RadioGroup<CalendarChangeScope>(
                    groupValue: scope,
                    onChanged: (value) => update(() => scope = value!),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final entry in {
                          CalendarChangeScope.only: 'この予定のみ',
                          CalendarChangeScope.following: 'この予定とこれ以降',
                          CalendarChangeScope.all: 'すべての予定',
                        }.entries)
                          RadioListTile<CalendarChangeScope>(
                            value: entry.key,
                            title: Text(entry.value),
                          ),
                      ],
                    ),
                  ),
                  if (scope == CalendarChangeScope.only)
                    Text(
                      deleting ? 'この予定だけを削除します。' : 'この予定だけを、繰り返さない予定として保存します。',
                    ),
                  if (scope == CalendarChangeScope.following)
                    const Text('これより前の予定は変わりません。'),
                  if (scope != CalendarChangeScope.only)
                    const Text('以前「この予定のみ」で変更した予定は残ります。'),
                  if (!deleting && scope == CalendarChangeScope.following)
                    const Text('以前削除した回も、変更後の繰り返しに含まれます。'),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('キャンセル'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, scope),
                child: Text(deleting ? '削除する' : '変更する'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _delete() async {
    final event = widget.event!;
    final scope = event.originalStartDateTime != null
        ? await _chooseScope(true)
        : null;
    if (!mounted || event.originalStartDateTime != null && scope == null) {
      return;
    }
    if (event.originalStartDateTime == null) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('予定を削除'),
          content: const Text('この予定を削除しますか？'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('キャンセル'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('削除する'),
            ),
          ],
        ),
      );
      if (!mounted || confirmed != true) return;
    }
    setState(() => _saving = true);
    try {
      await ref
          .read(calendarMutationCoordinatorProvider)
          .delete(event, expectedSeries: widget.series, scope: scope);
      if (mounted) Navigator.of(context).pop(const CalendarEventDeleted());
    } on ApplicationValidationException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) setState(() => _error = '削除できませんでした。再読み込みしてから再試行してください');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final deviceZone = ref.watch(deviceTimeZoneProvider).value;
    final inputState = ref.watch(calendarEventInputNotifierProvider(_session));
    final groups = ref.watch(calendarGroupSettingsNotifierProvider);
    final state = CalendarState(selectedDate: widget.date, isSaving: _saving);
    _labelId = inputState.selectedLabelKey;
    final labels = inputState.displayLabels
        .where(
          (label) => label.isSelectable || label.id == widget.event?.labelKey,
        )
        .toList();
    final preferences = ref.watch(calendarPreferencesNotifierProvider);
    final notificationPreferences = ref.watch(
      calendarNotificationPreferencesNotifierProvider,
    );
    final notificationSettings = notificationPreferences.value?.preferences;
    if (_notifications == null && notificationSettings != null) {
      _notifications = List.of(
        _allDay ? notificationSettings.allDay : notificationSettings.timed,
      );
      _initialNotifications = List.of(_notifications!);
    }
    final movingSeries =
        widget.event?.recurrenceRule != null &&
        _groupId != widget.event?.groupId;
    final errorText = _error.isEmpty
        ? null
        : Text(
            _error,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          );
    return _withDiscardScope(
      Scaffold(
        appBar: AppBar(leading: BackButton(onPressed: _close)),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.event == null ? '予定を追加' : '予定を編集',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    if (widget.event == null)
                      IconButton(
                        tooltip: '旅行を追加',
                        onPressed: _saving ? null : _addTrip,
                        icon: const Icon(Icons.flight_takeoff),
                      ),
                  ],
                ),
                if (widget.event != null)
                  Text(
                    '保存先: ${groups.groups.where((g) => g.id == widget.event!.groupId).firstOrNull?.name ?? widget.event!.groupId}',
                  ),
                const SizedBox(height: 16),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.only(
                      top: MediaQuery.textScalerOf(context).scale(8),
                    ),
                    child: Form(
                      key: _form,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 16,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          DropdownMenuFormField<String>(
                            selectOnly: true,
                            menuStyle: const MenuStyle(
                              alignment: AlignmentDirectional.bottomStart,
                            ),
                            requestFocusOnTap: false,
                            expandedInsets: EdgeInsets.zero,
                            key: ValueKey((
                              'calendar_event_group',
                              _groupId,
                              groups.groups
                                  .map((group) => (group.id, group.name))
                                  .toList()
                                  .toString(),
                            )),
                            initialSelection:
                                groups.groups.any((g) => g.id == _groupId)
                                ? _groupId
                                : null,
                            label: const Text('保存先グループ'),
                            decorationBuilder: (context, controller) =>
                                const InputDecoration(
                                  border: OutlineInputBorder(),
                                ),
                            dropdownMenuEntries: [
                              for (final group in groups.groups)
                                DropdownMenuEntry(
                                  value: group.id,
                                  label: group.name,
                                ),
                            ],
                            enabled: !(state.isSaving || !groups.groupsReady),
                            onSelected: (id) {
                              setState(() {
                                _groupId = id;
                                _labelId = 'group:';
                              });
                              unawaited(
                                ref
                                    .read(
                                      calendarEventInputNotifierProvider(
                                        _session,
                                      ).notifier,
                                    )
                                    .selectGroup(id),
                              );
                            },
                          ),
                          if (groups.groupsReady && groups.groups.isEmpty)
                            const Text('グループを作成するか、グループに参加してください'),
                          if (inputState.isLoading)
                            const LinearProgressIndicator(),
                          if (inputState.error.isNotEmpty)
                            Column(
                              children: [
                                Text(inputState.error),
                                TextButton(
                                  onPressed: () => ref
                                      .read(
                                        calendarEventInputNotifierProvider(
                                          _session,
                                        ).notifier,
                                      )
                                      .retry(),
                                  child: const Text('再試行'),
                                ),
                              ],
                            ),
                          TextFormField(
                            controller: _title,
                            onChanged: (_) => setState(() {}),
                            enabled: !state.isSaving,
                            decoration: const InputDecoration(
                              labelText: 'タイトル',
                              border: OutlineInputBorder(),
                            ),
                            validator: (value) =>
                                value == null || value.trim().isEmpty
                                ? 'タイトルを入力してください'
                                : null,
                          ),
                          DropdownMenuFormField<String>(
                            selectOnly: true,
                            menuStyle: const MenuStyle(
                              alignment: AlignmentDirectional.bottomStart,
                            ),
                            requestFocusOnTap: false,
                            expandedInsets: EdgeInsets.zero,
                            key: ValueKey((
                              'calendar_event_label',
                              _labelId,
                              labels
                                  .map(
                                    (label) => (
                                      label.id,
                                      label.name,
                                      label.isSelectable,
                                    ),
                                  )
                                  .toList()
                                  .toString(),
                              _groupId,
                              inputState.isLoading,
                            )),
                            initialSelection:
                                labels.any((label) => label.id == _labelId)
                                ? _labelId
                                : null,
                            label: const Text('色ラベル'),
                            decorationBuilder: (context, controller) =>
                                const InputDecoration(
                                  border: OutlineInputBorder(),
                                ),
                            dropdownMenuEntries: labels
                                .map(
                                  (label) => DropdownMenuEntry(
                                    value: label.id,
                                    enabled: label.isSelectable,
                                    label: label.name,
                                    labelWidget:
                                        label.labelType == 'member' &&
                                            label.isSelectable
                                        ? Semantics(
                                            label: label.name,
                                            excludeSemantics: true,
                                            child: Row(
                                              children: [
                                                Flexible(
                                                  child: Text(
                                                    label.name.substring(
                                                      0,
                                                      label.name.length -
                                                          'の予定'.length,
                                                    ),
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    maxLines: 1,
                                                  ),
                                                ),
                                                const Text('の予定'),
                                              ],
                                            ),
                                          )
                                        : Text(
                                            label.name,
                                            overflow: TextOverflow.ellipsis,
                                            maxLines: 1,
                                          ),
                                  ),
                                )
                                .toList(),
                            enabled:
                                !(state.isSaving ||
                                    movingSeries ||
                                    _groupId == null ||
                                    inputState.isLoading ||
                                    inputState.error.isNotEmpty),
                            onSelected: (value) {
                              if (value != null) {
                                ref
                                    .read(
                                      calendarEventInputNotifierProvider(
                                        _session,
                                      ).notifier,
                                    )
                                    .selectLabel(value);
                              }
                            },
                            validator: (value) =>
                                value == null ? '色ラベルを指定してください' : null,
                          ),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('終日'),
                            value: _allDay,
                            onChanged:
                                state.isSaving ||
                                    movingSeries ||
                                    notificationSettings == null ||
                                    _groupId == null ||
                                    inputState.isLoading ||
                                    inputState.error.isNotEmpty ||
                                    inputState.group == null ||
                                    !groups.groupsReady
                                ? null
                                : (value) => setState(() {
                                    _allDay = value;
                                    _notifications = List.of(
                                      value
                                          ? notificationSettings.allDay
                                          : notificationSettings.timed,
                                    );
                                  }),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (final start in [true, false]) ...[
                                if (!start) const SizedBox(height: 12),
                                DateTimeInputRow(
                                  dateText: _dateLabel(start),
                                  timeText: _timeLabel(start),
                                  showTime: !_allDay,
                                  timeKey: Key(
                                    'calendar_${start ? 'start' : 'end'}_time',
                                  ),
                                  onDatePressed: state.isSaving || movingSeries
                                      ? null
                                      : () => _pick(start, false),
                                  onTimePressed:
                                      state.isSaving ||
                                          movingSeries ||
                                          (start &&
                                              widget._duplicateSource == null &&
                                              preferences.value == null)
                                      ? null
                                      : () => _pick(start, true),
                                ),
                                if (!_allDay)
                                  TimeZoneSelector(
                                    label: start ? '開始タイムゾーン' : '終了タイムゾーン',
                                    zone: start
                                        ? _startZone
                                        : _effectiveEndZone,
                                    deviceZone: deviceZone,
                                    onChanged: state.isSaving || movingSeries
                                        ? null
                                        : (zone) => setState(
                                            () => _changeZone(start, zone),
                                          ),
                                  ),
                              ],
                            ],
                          ),
                          if (movingSeries)
                            const Text('系列全体の日時・繰り返し・取消情報を保持して移動します'),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('繰り返し'),
                            subtitle: Text(_recurrence.summary),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: state.isSaving || movingSeries
                                ? null
                                : () async {
                                    final value =
                                        await showCalendarRecurrencePicker(
                                          context,
                                          _recurrence,
                                          _start,
                                        );
                                    if (value != null && mounted) {
                                      setState(() {
                                        _recurrence = value;
                                        _recurrenceEdited = true;
                                      });
                                    }
                                  },
                          ),
                          if (notificationSettings != null)
                            CalendarNotificationEditor(
                              allDay: _allDay,
                              values: _notifications ?? [],
                              enabled: !state.isSaving,
                              onChanged: (value) =>
                                  setState(() => _notifications = value),
                            ),
                          if (notificationPreferences.hasError)
                            TextButton(
                              onPressed: () => ref.invalidate(
                                calendarNotificationPreferencesNotifierProvider,
                              ),
                              child: const Text('通知設定を再取得'),
                            ),
                          if (!_allDay &&
                              widget._duplicateSource == null &&
                              preferences.hasError)
                            TextButton(
                              onPressed: () => ref.invalidate(
                                calendarPreferencesNotifierProvider,
                              ),
                              child: const Text('標準時間を再取得'),
                            ),
                          TextFormField(
                            controller: _url,
                            onChanged: (_) => setState(() {}),
                            enabled: !state.isSaving,
                            keyboardType: TextInputType.url,
                            decoration: InputDecoration(
                              labelText: 'URL',
                              border: const OutlineInputBorder(),
                              suffixIcon: IconButton(
                                tooltip: 'URLを開く',
                                icon: const Icon(Icons.open_in_new),
                                onPressed:
                                    state.isSaving || _url.text.trim().isEmpty
                                    ? null
                                    : _openUrl,
                              ),
                            ),
                          ),
                          TextFormField(
                            controller: _memo,
                            onChanged: (_) => setState(() {}),
                            enabled: !state.isSaving,
                            minLines: 3,
                            maxLines: null,
                            keyboardType: TextInputType.multiline,
                            decoration: const InputDecoration(
                              labelText: 'メモ',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          CalendarLocationField(
                            controller: _locationName,
                            enabled: !state.isSaving,
                            onChanged: (_) => setState(() {
                              _latitude = null;
                              _longitude = null;
                            }),
                            onSelected: (candidate) => setState(() {
                              _latitude = candidate.coordinate.latitude;
                              _longitude = candidate.coordinate.longitude;
                            }),
                          ),
                          if (widget._duplicateSource == null &&
                              errorText != null)
                            errorText,
                        ],
                      ),
                    ),
                  ),
                ),
                if (widget._duplicateSource != null && errorText != null)
                  errorText,
                const SizedBox(height: 24),
                OverflowBar(
                  alignment: MainAxisAlignment.end,
                  spacing: 8,
                  overflowSpacing: 8,
                  children: [
                    if (widget.event != null)
                      TextButton(
                        onPressed: state.isSaving ? null : _delete,
                        child: const Text('削除'),
                      ),
                    TextButton(
                      onPressed: state.isSaving ? null : _close,
                      child: const Text('キャンセル'),
                    ),
                    ElevatedButton(
                      onPressed:
                          state.isSaving ||
                              notificationSettings == null ||
                              _groupId == null ||
                              inputState.isLoading ||
                              inputState.error.isNotEmpty ||
                              inputState.group == null ||
                              !groups.groupsReady
                          ? null
                          : _save,
                      child: Text(state.isSaving ? '保存中' : '保存'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
