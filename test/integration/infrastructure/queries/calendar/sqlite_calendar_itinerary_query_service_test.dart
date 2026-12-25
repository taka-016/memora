import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memora/application/models/calendar_event_period.dart';
import 'package:memora/infrastructure/database/offline_database.dart';
import 'package:memora/infrastructure/queries/calendar/sqlite_calendar_itinerary_query_service.dart';

void main() {
  late OfflineDatabase db;
  late SqliteCalendarItineraryQueryService service;

  setUp(() async {
    db = OfflineDatabase(NativeDatabase.memory());
    service = SqliteCalendarItineraryQueryService(db);
    await db.insertRow('trip_entries', {
      'id': 'trip',
      'group_id': 'group',
      'year': 2020,
      'name': '登録年が異なる旅行',
      'start_date': 20200101,
      'end_date': 20200102,
    });
    await db.insertRow('trip_entries', {
      'id': 'other-trip',
      'group_id': 'other-group',
      'year': 2026,
      'name': '別グループ',
    });
  });

  tearDown(() => db.close());

  Future<void> insertItem(
    String id, {
    String tripId = 'trip',
    DateTime? start,
    DateTime? end,
  }) => db.insertRow('itinerary_items', {
    'id': id,
    'trip_id': tripId,
    'name': id,
    'start_date_time': start?.microsecondsSinceEpoch,
    'end_date_time': end?.microsecondsSinceEpoch,
  });

  test('旅行期間に関係なく表示期間に重なる両日時設定済み旅程だけを取得する', () async {
    await insertItem(
      '期間前から継続',
      start: DateTime(2026, 11, 30, 20),
      end: DateTime(2026, 12, 1, 1),
    );
    await insertItem(
      '期間内',
      start: DateTime(2026, 12, 15, 8),
      end: DateTime(2026, 12, 15, 9),
    );
    await insertItem(
      '期間外',
      start: DateTime(2027, 1, 1),
      end: DateTime(2027, 1, 2),
    );
    await insertItem('開始未設定', end: DateTime(2026, 12, 10));
    await insertItem('終了未設定', start: DateTime(2026, 12, 10));
    await insertItem(
      '別グループ',
      tripId: 'other-trip',
      start: DateTime(2026, 12, 10),
      end: DateTime(2026, 12, 11),
    );

    final result = await service.getCalendarItineraryItems(
      'group',
      period: CalendarEventPeriod(
        from: DateTime(2026, 12, 1),
        to: DateTime(2027, 1, 1),
      ),
    );

    expect(result.map((item) => item.id), ['期間前から継続', '期間内']);
    expect(result.every((item) => item.groupId == 'group'), isTrue);
    expect(result.every((item) => item.tripId == 'trip'), isTrue);
  });

  test('旅行は登録年に関係なく表示期間に重なる両日付設定済みのものだけ取得する', () async {
    for (final (id, groupId, start, end) in [
      ('期間前から継続', 'group', DateTime(2026, 11, 30), DateTime(2026, 12, 2)),
      ('期間内', 'group', DateTime(2026, 12, 3), DateTime(2026, 12, 3)),
      ('期間外', 'group', DateTime(2027, 1, 1), DateTime(2027, 1, 2)),
      ('開始未設定', 'group', null, DateTime(2026, 12, 3)),
      ('終了未設定', 'group', DateTime(2026, 12, 3), null),
      ('別グループ', 'other-group', DateTime(2026, 12, 3), DateTime(2026, 12, 4)),
    ]) {
      await db.insertRow('trip_entries', {
        'id': id,
        'group_id': groupId,
        'year': 2020,
        'start_date': start == null
            ? null
            : start.year * 10000 + start.month * 100 + start.day,
        'end_date': end == null
            ? null
            : end.year * 10000 + end.month * 100 + end.day,
      });
    }
    final result = await service.getCalendarTrips(
      'group',
      period: CalendarEventPeriod(
        from: DateTime(2026, 12, 1),
        to: DateTime(2027, 1, 1),
      ),
    );
    expect(result.map((trip) => trip.id), ['期間前から継続', '期間内']);
  });
}
