import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/native.dart';
import 'package:memora/application/dtos/group/group_dto.dart';
import 'package:memora/application/models/app_mode.dart';
import 'package:memora/infrastructure/config/resolved_app_mode_provider.dart';
import 'package:memora/infrastructure/database/offline_database.dart';
import 'package:memora/composition_root/providers/offline_database_provider.dart';
import 'package:memora/composition_root/providers/calendar_widget_providers.dart';

void main() {
  test('ウィジェットのモード別構成で旅行一覧を経由せずSQLiteの旅程を取得する', () async {
    final db = OfflineDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await db.insertRow('trip_entries', {
      'id': 'trip',
      'group_id': 'g',
      'year': 2020,
    });
    await db.insertRow('itinerary_items', {
      'id': 'item',
      'trip_id': 'trip',
      'name': '朝食',
      'start_date_time': DateTime(2026, 12, 2, 8).microsecondsSinceEpoch,
      'end_date_time': DateTime(2026, 12, 2, 9).microsecondsSinceEpoch,
    });
    final container = ProviderContainer(
      overrides: [
        appModeProvider.overrideWithValue(AppMode.offline),
        offlineDatabaseProvider.overrideWithValue(db),
      ],
    );
    addTearDown(container.dispose);
    final cache = (await container
        .read(getAndroidWidgetCalendarCacheUsecaseProvider)
        .execute([
          const GroupDto(id: 'g', ownerId: 'o', name: '家族', members: []),
        ], DateTime(2026, 12)))!;
    final day = (cache['days'] as List).singleWhere(
      (d) => d['date'] == '2026-12-02',
    );
    expect((day['events'] as List).single['itineraryItemId'], 'item');
  });
}
