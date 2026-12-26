import 'package:timezone/data/latest_all.dart' as data;
import 'package:timezone/timezone.dart' as tz;
import 'package:memora_core/domain/services/calendar/calendar_time_zone.dart';
import 'package:memora_core/domain/exceptions/validation_exception.dart';

class IanaCalendarTimeZone implements CalendarTimeZone {
  IanaCalendarTimeZone() {
    if (!_initialized) {
      data.initializeTimeZones();
      _initialized = true;
    }
  }
  static bool _initialized = false;
  static final _offsetPattern = RegExp(
    r'^(?:GMT|UTC)?([+-])([01][0-9]):([0-5][0-9])$',
  );

  Duration? _fixedOffset(String zone) {
    final match = _offsetPattern.firstMatch(zone);
    if (match == null) return null;
    final minutes = int.parse(match[2]!) * 60 + int.parse(match[3]!);
    if (minutes > 18 * 60) return null;
    return Duration(minutes: match[1] == '-' ? -minutes : minutes);
  }

  bool supports(String zone) {
    if (_fixedOffset(zone) != null) return true;
    try {
      _location(zone);
      return true;
    } on ValidationException {
      return false;
    }
  }

  tz.Location _location(String zone) {
    try {
      return tz.getLocation(zone);
    } catch (_) {
      throw ValidationException('未対応のタイムゾーンです: $zone');
    }
  }

  DateTime startOfDay(DateTime day, String zone) =>
      resolve(day, zone) ??
      tz.TZDateTime(_location(zone), day.year, day.month, day.day).toUtc();

  @override
  List<DateTime> skippedDates(
    DateTime wallStart,
    DateTime before,
    String zone,
  ) {
    if (_fixedOffset(zone) != null) return const [];
    final location = _location(zone);
    final skipped = <DateTime>{};
    final time = wallStart.difference(
      DateTime.utc(wallStart.year, wallStart.month, wallStart.day),
    );
    for (final transition in location.transitionAt) {
      final oldOffset = location.timeZone(transition - 1).offset;
      final newOffset = location.timeZone(transition).offset;
      if (newOffset <= oldOffset) continue;
      final instant = DateTime.fromMillisecondsSinceEpoch(
        transition,
        isUtc: true,
      );
      final gapStart = instant.add(oldOffset);
      final gapEnd = instant.add(newOffset);
      for (
        var day = DateTime.utc(gapStart.year, gapStart.month, gapStart.day);
        day.isBefore(gapEnd) && day.isBefore(before);
        day = day.add(const Duration(days: 1))
      ) {
        final wall = day.add(time);
        if (!wall.isBefore(wallStart) &&
            !wall.isBefore(gapStart) &&
            wall.isBefore(gapEnd) &&
            resolve(wall, zone) == null) {
          skipped.add(day);
        }
      }
    }
    return skipped.toList()..sort();
  }

  @override
  DateTime local(DateTime instant, String zone) {
    final offset = _fixedOffset(zone);
    if (offset != null) return instant.toUtc().add(offset);
    final value = tz.TZDateTime.from(instant, _location(zone));
    return DateTime.utc(
      value.year,
      value.month,
      value.day,
      value.hour,
      value.minute,
      value.second,
      value.millisecond,
      value.microsecond,
    );
  }

  @override
  DateTime? resolve(DateTime wallTime, String zone) {
    final fixedOffset = _fixedOffset(zone);
    if (fixedOffset != null) return wallTime.subtract(fixedOffset);
    final location = _location(zone);
    final matches = <DateTime>[];
    for (final offset in location.zones.map((z) => z.offset).toSet()) {
      final instant = wallTime.subtract(offset);
      if (local(instant, zone) == wallTime) matches.add(instant);
    }
    matches.sort();
    return matches.isEmpty ? null : matches.first;
  }
}

final calendarZone = IanaCalendarTimeZone();

DateTime displayTime(DateTime instant, String? zone) {
  if (zone == null) return instant.toLocal();
  return calendarZone.local(instant, zone);
}
