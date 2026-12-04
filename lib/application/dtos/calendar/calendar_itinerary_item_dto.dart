import 'package:equatable/equatable.dart';

class CalendarItineraryItemDto extends Equatable {
  const CalendarItineraryItemDto({
    required this.id,
    required this.groupId,
    required this.tripId,
    required this.name,
    required this.startDateTime,
    required this.endDateTime,
    this.memo,
  });

  final String id;
  final String groupId;
  final String tripId;
  final String name;
  final DateTime startDateTime;
  final DateTime endDateTime;
  final String? memo;

  @override
  List<Object?> get props => [
    id,
    groupId,
    tripId,
    name,
    startDateTime,
    endDateTime,
    memo,
  ];
}
