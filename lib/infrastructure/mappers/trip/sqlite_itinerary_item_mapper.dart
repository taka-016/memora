import 'package:memora/application/models/app_capabilities.dart';
import 'package:memora/application/models/app_mode.dart';
import 'package:memora/domain/entities/trip/itinerary_item.dart';
import 'package:memora/application/dtos/trip/itinerary_item_dto.dart';
import 'package:memora/infrastructure/database/sqlite_values.dart';

class SqliteItineraryItemMapper {
  static ItineraryItemDto fromRow(Map<String, Object?> row) => ItineraryItemDto(
    id: row['id'] as String,
    tripId: row['trip_id'] as String,
    name: row['name'] as String,
    startDateTime: SqliteValues.date(row['start_date_time']),
    endDateTime: SqliteValues.date(row['end_date_time']),
    startTimeZone: row['start_time_zone'] as String?,
    endTimeZone: row['end_time_zone'] as String?,
    memo: row['memo'] as String?,
  );
  static Map<String, Object?> toRow(ItineraryItem value) {
    validate(value);
    return {
      'id': value.id,
      'trip_id': value.tripId,
      'name': value.name,
      'start_date_time': value.startDateTime?.microsecondsSinceEpoch,
      'end_date_time': value.endDateTime?.microsecondsSinceEpoch,
      'start_time_zone': value.startTimeZone,
      'end_time_zone': value.endTimeZone,
      'memo': value.memo,
    };
  }

  static void validate(ItineraryItem value) {
    if (value.locationId != null) {
      AppCapabilities.forMode(AppMode.offline)
          .requireAvailable(AppFeature.maps);
    }
  }
}
