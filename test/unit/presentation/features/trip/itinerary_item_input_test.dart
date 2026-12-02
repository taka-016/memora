import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:memora/presentation/features/trip/itinerary_item_edit_bottom_sheet.dart';

void main() {
  for (final requiredDateTimes in [false, true]) {
    test('日時未設定はカレンダー経由の必須指定=$requiredDateTimesに従って保存を判定する', () {
      final result = buildItineraryItemFromInput(
        id: 'item',
        tripId: 'trip',
        nameInput: '朝食',
        startDate: null,
        startTime: null,
        endDate: null,
        endTime: null,
        memoInput: '',
        requireDateTimes: requiredDateTimes,
      );
      expect(result.item != null, !requiredDateTimes);
      expect(result.errorMessage != null, requiredDateTimes);
    });
  }
  test('カレンダー経由では日付だけでなく開始時刻と終了時刻も必須にする', () {
    for (final start in [true, false]) {
      final result = buildItineraryItemFromInput(
        id: 'item',
        tripId: 'trip',
        nameInput: '朝食',
        startDate: DateTime(2026, 12, 2),
        startTime: start ? null : const TimeOfDay(hour: 8, minute: 0),
        endDate: DateTime(2026, 12, 2),
        endTime: start ? const TimeOfDay(hour: 9, minute: 0) : null,
        memoInput: '',
        requireDateTimes: true,
      );
      expect(result.item, isNull);
      expect(result.errorMessage, contains('日時'));
    }
  });
}
