import 'package:memora_core/core/time/calendar_event_duration.dart';
import 'package:memora_core/domain/entities/calendar/calendar_event_override.dart';
import 'package:memora_core/core/time/iana_calendar_time_zone.dart';
import 'package:equatable/equatable.dart';

// ignore: constant_identifier_names
const _UNSET_COORDINATE = Object();

enum CalendarEventSource { calendar, itinerary, trip, external }

class CalendarEventDto extends Equatable {
  const CalendarEventDto({
    this.version,
    this.overridesFingerprint,
    required this.id,
    required this.groupId,
    this.labelId = '',
    this.labelType = 'custom',
    this.memberId = '',
    required this.title,
    required this.startDateTime,
    required this.endDateTime,
    this.url = '',
    this.memo = '',
    this.locationName = '',
    this.latitude,
    this.longitude,
    required this.isAllDay,
    this.recurrenceRule,
    this.recurrenceEndDateTime,
    this.timeZone,
    this.endTimeZone,
    this.overrides = const [],
    this.notificationMinutesBefore = const [],
    this.originalStartDateTime,
    this.source = CalendarEventSource.calendar,
    this.tripId = '',
    this.itineraryItemId = '',
  });

  final int? version;
  final String? overridesFingerprint;
  final String url;
  final String memo;
  final String locationName;
  final double? latitude;
  final double? longitude;
  final String id;
  final String groupId;
  final String labelId;
  final String labelType;
  final String memberId;
  final CalendarEventSource source;
  final String tripId;
  final String itineraryItemId;

  String get displayId => [
    source.name,
    groupId,
    tripId,
    itineraryItemId,
    id,
    originalStartDateTime?.microsecondsSinceEpoch ?? '',
  ].join(':');

  String get labelKey => switch (labelType) {
    'group' => 'group:',
    'member' => 'member:$memberId',
    _ => labelId,
  };
  final String title;
  final DateTime startDateTime;
  final DateTime endDateTime;
  Duration get duration =>
      calendarEventDuration(startDateTime, endDateTime, isAllDay);
  final bool isAllDay;
  final List<int> notificationMinutesBefore;
  final String? recurrenceRule;
  final DateTime? recurrenceEndDateTime;
  final String? timeZone;
  final String? endTimeZone;
  DateTime get displayStart =>
      isAllDay ? startDateTime : displayTime(startDateTime, timeZone);
  DateTime get displayEnd => isAllDay
      ? endDateTime
      : displayTime(
          endDateTime,
          source == CalendarEventSource.itinerary
              ? endTimeZone
              : endTimeZone ?? timeZone,
        );
  final List<CalendarEventOverride> overrides;
  final DateTime? originalStartDateTime;

  CalendarEventDto copyWith({
    int? version,
    String? overridesFingerprint,
    String? id,
    String? groupId,
    String? labelId,
    String? labelType,
    String? memberId,
    String? url,
    String? memo,
    String? locationName,
    Object? latitude = _UNSET_COORDINATE,
    Object? longitude = _UNSET_COORDINATE,
    String? title,
    DateTime? startDateTime,
    DateTime? endDateTime,
    bool? isAllDay,
    List<int>? notificationMinutesBefore,
    String? recurrenceRule,
    DateTime? recurrenceEndDateTime,
    String? timeZone,
    String? endTimeZone,
    List<CalendarEventOverride>? overrides,
    DateTime? originalStartDateTime,
    CalendarEventSource? source,
    String? tripId,
    String? itineraryItemId,
  }) {
    return CalendarEventDto(
      version: version ?? this.version,
      overridesFingerprint: overridesFingerprint ?? this.overridesFingerprint,
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      labelId: labelId ?? this.labelId,
      labelType: labelType ?? this.labelType,
      memberId: memberId ?? this.memberId,
      url: url ?? this.url,
      memo: memo ?? this.memo,
      locationName: locationName ?? this.locationName,
      latitude: identical(latitude, _UNSET_COORDINATE)
          ? this.latitude
          : latitude as double?,
      longitude: identical(longitude, _UNSET_COORDINATE)
          ? this.longitude
          : longitude as double?,
      title: title ?? this.title,
      startDateTime: startDateTime ?? this.startDateTime,
      endDateTime: endDateTime ?? this.endDateTime,
      isAllDay: isAllDay ?? this.isAllDay,
      notificationMinutesBefore:
          notificationMinutesBefore ?? this.notificationMinutesBefore,
      recurrenceRule: recurrenceRule ?? this.recurrenceRule,
      recurrenceEndDateTime:
          recurrenceEndDateTime ?? this.recurrenceEndDateTime,
      timeZone: timeZone ?? this.timeZone,
      endTimeZone: endTimeZone ?? this.endTimeZone,
      overrides: overrides ?? this.overrides,
      originalStartDateTime:
          originalStartDateTime ?? this.originalStartDateTime,
      source: source ?? this.source,
      tripId: tripId ?? this.tripId,
      itineraryItemId: itineraryItemId ?? this.itineraryItemId,
    );
  }

  @override
  List<Object?> get props => [
    version,
    id,
    groupId,
    labelId,
    labelType,
    memberId,
    url,
    memo,
    locationName,
    latitude,
    longitude,
    title,
    startDateTime,
    endDateTime,
    isAllDay,
    notificationMinutesBefore,
    recurrenceRule,
    recurrenceEndDateTime,
    timeZone,
    endTimeZone,
    overrides,
    originalStartDateTime,
    source,
    tripId,
    itineraryItemId,
  ];
}
