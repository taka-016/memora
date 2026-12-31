import 'package:memora_core/application/dtos/calendar/calendar_event_dto.dart';
import 'package:memora_core/application/models/calendar_display_period.dart';
import 'package:memora_core/domain/exceptions/validation_exception.dart';
import 'package:memora_core/infrastructure/services/iana_calendar_time_zone.dart';

import 'group_selection.dart';

typedef CalendarLoader = Future<List<CalendarEventDto>> Function(
  String groupId,
  CalendarEventSource source,
  CalendarDisplayPeriod period,
  String timeZone,
);

class CalendarEvents {
  const CalendarEvents(this.loadGroups, this.load);

  final GroupLoader loadGroups;
  final CalendarLoader load;

  static const name = 'get_calendar_events';
  static const schema = {
    'name': name,
    'description':
        '指定期間に重なる予定・旅行・旅程を取得する。端末カレンダーは対象外。'
        'アプリと同じ権限・データ・表示地域で同じ対象を重複なく取得する。'
        '所属が1件ならグループ名は省略可。groupNamesが返ったら利用者に確認する。'
        '1月31日〜2月2日の旅行は2月だけの照会でも全期間を返し、'
        '1月と2月の宿泊分をDVCポイント照会と組み合わせられる。',
    'annotations': {'readOnlyHint': true},
    'inputSchema': {
      'type': 'object',
      'properties': {
        'groupName': {'type': 'string', 'description': '所属グループ名（省略可）'},
        'startDate': {'type': 'string', 'description': '開始日（YYYY-MM-DD、当日を含む）'},
        'endDate': {'type': 'string', 'description': '終了日（YYYY-MM-DD、当日を含む）'},
        'timeZone': {'type': 'string', 'description': '端末と同じ表示地域のIANA名'},
      },
      'required': ['startDate', 'endDate', 'timeZone'],
      'additionalProperties': false,
    },
  };

  Future<Map<String, Object>?> execute(
    String uid,
    Map<String, Object?> input,
  ) async {
    final groupName = parseGroupName(input['groupName']);
    final first = _parseDate(input['startDate'], '開始日');
    final last = _parseDate(input['endDate'], '終了日');
    if (last.isBefore(first))
      throw const FormatException('終了日は開始日以降を指定してください。');
    final zone = input['timeZone'];
    if (zone is! String || zone.isEmpty) {
      throw const FormatException('表示地域をIANA名で指定してください。');
    }

    final timeZone = IanaCalendarTimeZone();
    final afterLast = DateTime.utc(last.year, last.month, last.day + 1);
    final CalendarDisplayPeriod period;
    try {
      period = CalendarDisplayPeriod(
        useEventTimeZone: false,
        from: timeZone.startOfDay(first, zone),
        to: timeZone.startOfDay(afterLast, zone),
        firstDate: first,
        afterLastDate: afterLast,
      );
    } on ValidationException catch (error) {
      throw FormatException(error.message);
    }

    final scope = {
      'startDate': _date(first),
      'endDate': _date(last),
      'timeZone': zone,
    };
    final (group, response) = await selectGroup(
      loadGroups,
      uid,
      groupName,
      scope,
      scopeLabel: '期間',
    );
    if (group == null) return response;
    final results = await Future.wait([
      _result(group.key, CalendarEventSource.calendar, period, timeZone, zone),
      _result(group.key, CalendarEventSource.trip, period, timeZone, zone),
      _result(group.key, CalendarEventSource.itinerary, period, timeZone, zone),
    ]);
    return {
      ...scope,
      'groupName': group.value,
      'events': results[0],
      'trips': results[1],
      'itineraryItems': results[2],
    };
  }

  Future<Map<String, Object>> _result(
    String groupId,
    CalendarEventSource source,
    CalendarDisplayPeriod period,
    IanaCalendarTimeZone timeZone,
    String zone,
  ) async {
    try {
      final events = await load(groupId, source, period, zone);
      return {
        'status': 'ok',
        'items': [
          for (final event in events)
            {
              'type': source.name,
              'id': event.id,
              'title': event.title,
              'isAllDay': event.isAllDay,
              'start': event.isAllDay
                  ? _date(event.startDateTime)
                  : _instant(event.startDateTime, timeZone, zone),
              'end': event.isAllDay
                  ? _date(event.endDateTime)
                  : _instant(event.endDateTime, timeZone, zone),
              if (source != CalendarEventSource.calendar)
                'tripId': event.tripId,
              if (source == CalendarEventSource.itinerary)
                'itineraryItemId': event.itineraryItemId,
            },
        ],
      };
    } catch (_) {
      return {'status': 'error', 'reason': 'データの取得または変換に失敗しました。'};
    }
  }
}

DateTime _parseDate(Object? value, String label) {
  if (value is String &&
      RegExp(r'^[0-9]{4}-[0-9]{2}-[0-9]{2}$').hasMatch(value)) {
    final date = DateTime.tryParse('${value}T00:00:00Z');
    if (date != null && date.year > 0 && _date(date) == value)
      return date.toUtc();
  }
  throw FormatException('${label}を有効なYYYY-MM-DD形式で指定してください。');
}

String _date(DateTime day) => day.toIso8601String().split('T').first;

String _instant(DateTime instant, IanaCalendarTimeZone timeZone, String zone) {
  final wall = timeZone.local(instant, zone);
  final offset = wall.difference(instant);
  final minutes = offset.inMinutes.abs();
  final hoursText = (minutes ~/ 60).toString().padLeft(2, '0');
  final minutesText = (minutes % 60).toString().padLeft(2, '0');
  final sign = offset.isNegative ? '-' : '+';
  return '${wall.toIso8601String().replaceFirst('Z', '')}$sign$hoursText:$minutesText';
}
