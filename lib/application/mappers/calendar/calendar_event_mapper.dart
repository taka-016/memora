import 'package:memora/application/dtos/calendar/calendar_event_dto.dart';
import 'package:memora/domain/entities/calendar/calendar_event.dart';

class CalendarEventMapper {
  static CalendarEvent toEntity(CalendarEventDto value) {
    return CalendarEvent(
      id: value.id,
      version: value.version,
      overridesFingerprint: value.overridesFingerprint,
      groupId: value.groupId,
      labelId: value.labelId,

      labelType: value.labelType,

      memberId: value.memberId,
      url: value.url,
      memo: value.memo,
      locationName: value.locationName,
      latitude: value.latitude,
      longitude: value.longitude,
      title: value.title,
      startDateTime: value.startDateTime,
      endDateTime: value.endDateTime,
      notificationMinutesBefore: value.notificationMinutesBefore,
      isAllDay: value.isAllDay,
      recurrenceRule: value.recurrenceRule,
      timeZone: value.timeZone,
      endTimeZone: value.endTimeZone,
      overrides: value.overrides,
    );
  }

  static CalendarEventDto toDto(CalendarEvent value) {
    return CalendarEventDto(
      id: value.id,
      version: value.version,
      overridesFingerprint: value.overridesFingerprint,
      groupId: value.groupId,
      labelId: value.labelId,

      labelType: value.labelType,

      memberId: value.memberId,
      url: value.url,
      memo: value.memo,
      locationName: value.locationName,
      latitude: value.latitude,
      longitude: value.longitude,
      title: value.title,
      startDateTime: value.startDateTime,
      endDateTime: value.endDateTime,
      notificationMinutesBefore: value.notificationMinutesBefore,
      isAllDay: value.isAllDay,
      recurrenceRule: value.recurrenceRule,
      timeZone: value.timeZone,
      endTimeZone: value.endTimeZone,
      overrides: value.overrides,
    );
  }
}
