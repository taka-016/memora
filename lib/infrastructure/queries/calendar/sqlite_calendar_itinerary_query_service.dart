import 'package:memora/application/mappers/calendar/itinerary_calendar_event_mapper.dart';
import 'package:drift/drift.dart';
import 'package:memora/application/dtos/calendar/calendar_itinerary_item_dto.dart';
import 'package:memora/application/models/calendar_event_period.dart';
import 'package:memora/application/queries/calendar/calendar_itinerary_query_service.dart';
import 'package:memora/infrastructure/database/offline_database.dart';
import 'package:memora/infrastructure/database/sqlite_values.dart';
import 'package:memora/application/dtos/trip/trip_entry_dto.dart';
import 'package:memora/infrastructure/mappers/trip/sqlite_trip_entry_mapper.dart';

class SqliteCalendarItineraryQueryService
    implements CalendarItineraryQueryService {
  const SqliteCalendarItineraryQueryService(this.db);

  final OfflineDatabase db;

  @override
  Future<List<TripEntryDto>> getCalendarTrips(
    String groupId, {
    required CalendarEventPeriod period,
  }) async {
    final rows = await db
        .customSelect(
          'SELECT * FROM trip_entries WHERE group_id = ? '
          'AND start_date IS NOT NULL AND end_date IS NOT NULL '
          'AND end_date >= ? AND start_date < ? '
          'ORDER BY start_date, end_date, id',
          variables: [
            Variable(groupId),
            Variable(SqliteValues.dateKey(period.from)!),
            Variable(SqliteValues.dateKey(period.to)!),
          ],
        )
        .get();
    return [for (final row in rows) SqliteTripEntryMapper.fromRow(row.data)];
  }

  @override
  Future<List<CalendarItineraryItemDto>> getCalendarItineraryItems(
    String groupId, {
    required CalendarEventPeriod period,
  }) async {
    final rows = await db
        .customSelect(
          'SELECT i.*, t.group_id FROM itinerary_items i '
          'JOIN trip_entries t ON t.id = i.trip_id '
          'WHERE t.group_id = ? '
          'AND i.start_date_time IS NOT NULL '
          'AND i.end_date_time IS NOT NULL '
          'AND i.end_date_time >= ? '
          'AND i.start_date_time < ? '
          'ORDER BY i.start_date_time, i.end_date_time, i.id',
          variables: [
            Variable(groupId),
            Variable(period.queryFrom.microsecondsSinceEpoch),
            Variable(period.queryTo.microsecondsSinceEpoch),
          ],
        )
        .get();
    final items = [
      for (final row in rows)
        CalendarItineraryItemDto(
          id: row.read<String>('id'),
          groupId: row.read<String>('group_id'),
          tripId: row.read<String>('trip_id'),
          name: row.read<String>('name'),
          startDateTime: SqliteValues.date(row.read<int>('start_date_time'))!,
          endDateTime: SqliteValues.date(row.read<int>('end_date_time'))!,
          startTimeZone: row.readNullable<String>('start_time_zone'),
          endTimeZone: row.readNullable<String>('end_time_zone'),
          memo: row.readNullable<String>('memo'),
        ),
    ];
    return items
        .where(
          (item) => period.display.includes(
            ItineraryCalendarEventMapper.toCalendarEvent(item),
          ),
        )
        .toList();
  }
}
