import 'package:memora_core/core/time/iana_calendar_time_zone.dart';
import 'package:equatable/equatable.dart';
import 'package:memora_core/application/dtos/copy_with_helper.dart';
import 'package:memora_core/application/dtos/trip/location_dto.dart';

class ItineraryItemDto extends Equatable {
  const ItineraryItemDto({
    required this.id,
    required this.tripId,
    required this.name,
    this.startDateTime,
    this.endDateTime,
    this.startTimeZone,
    this.endTimeZone,
    this.memo,
    this.locationId,
    this.location,
  });

  final String id;
  final String tripId;
  final String name;
  final DateTime? startDateTime;
  final DateTime? endDateTime;
  final String? startTimeZone;
  final String? endTimeZone;
  DateTime? get displayStart =>
      startDateTime == null ? null : displayTime(startDateTime!, startTimeZone);
  DateTime? get displayEnd =>
      endDateTime == null ? null : displayTime(endDateTime!, endTimeZone);
  final String? memo;
  final String? locationId;
  final LocationDto? location;

  ItineraryItemDto copyWith({
    String? id,
    String? tripId,
    String? name,
    String? startTimeZone,
    String? endTimeZone,
    Object? startDateTime = copyWithPlaceholder,
    Object? endDateTime = copyWithPlaceholder,
    Object? memo = copyWithPlaceholder,
    Object? locationId = copyWithPlaceholder,
    Object? location = copyWithPlaceholder,
  }) {
    return ItineraryItemDto(
      id: id ?? this.id,
      tripId: tripId ?? this.tripId,
      name: name ?? this.name,
      startTimeZone: startTimeZone ?? this.startTimeZone,
      endTimeZone: endTimeZone ?? this.endTimeZone,
      startDateTime: resolveCopyWithValue<DateTime>(
        startDateTime,
        this.startDateTime,
        'startDateTime',
      ),
      endDateTime: resolveCopyWithValue<DateTime>(
        endDateTime,
        this.endDateTime,
        'endDateTime',
      ),
      memo: resolveCopyWithValue<String>(memo, this.memo, 'memo'),
      locationId: resolveCopyWithValue<String>(
        locationId,
        this.locationId,
        'locationId',
      ),
      location: resolveCopyWithValue<LocationDto>(
        location,
        this.location,
        'location',
      ),
    );
  }

  @override
  List<Object?> get props => [
    id,
    tripId,
    name,
    startDateTime,
    endDateTime,
    startTimeZone,
    endTimeZone,
    memo,
    locationId,
    location,
  ];
}
