import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:memora/application/dtos/trip/trip_entry_dto.dart';
import 'package:memora/application/dtos/trip/task_dto.dart';
import 'package:memora/application/dtos/trip/location_dto.dart';
import 'package:memora/application/dtos/trip/itinerary_item_dto.dart';
import 'package:memora/application/usecases/trip/save_calendar_itinerary_item_usecase.dart';
import 'package:memora/application/usecases/trip/update_trip_entry_usecase.dart';
import 'package:memora/application/exceptions/application_validation_exception.dart';

import 'save_calendar_itinerary_item_usecase_test.mocks.dart';

@GenerateNiceMocks([MockSpec<UpdateTripEntryUsecase>()])
void main() {
  const original = TripEntryDto(
    id: 'trip',
    groupId: 'g',
    year: 2026,
    version: 7,
    tasks: [
      TaskDto(
        id: 'task',
        tripId: 'trip',
        name: '予約',
        orderIndex: 0,
        isCompleted: false,
      ),
    ],
    locations: [
      LocationDto(
        id: 'place',
        tripId: 'trip',
        groupId: 'g',
        latitude: 35,
        longitude: 139,
      ),
    ],
    itineraryItems: [
      ItineraryItemDto(id: 'first', tripId: 'trip', name: '朝食'),
      ItineraryItemDto(id: 'second', tripId: 'trip', name: '観光'),
    ],
  );
  for (final isNew in [true, false]) {
    test('旅程の新規追加=$isNewで旅行の期待バージョンと他の子データを保って保存する', () async {
      final update = MockUpdateTripEntryUsecase();
      final item = ItineraryItemDto(
        id: isNew ? 'new' : 'first',
        tripId: 'trip',
        name: '変更後',
      );
      final result = await SaveCalendarItineraryItemUsecase(
        update,
      ).execute(original, item, isNew: isNew, locations: original.locations!);
      final saved =
          verify(update.execute(captureAny)).captured.single as TripEntryDto;
      expect(result, saved);
      expect(saved.version, 7);
      expect(saved.tasks, original.tasks);
      expect(saved.locations, original.locations);
      expect(
        saved.itineraryItems!.where((e) => e.id == 'second').single.name,
        '観光',
      );
      expect(saved.itineraryItems!.where((e) => e.id == item.id).single, item);
      expect(saved.itineraryItems, hasLength(isNew ? 3 : 2));
    });
  }
  test('編集対象が旅行に存在しない場合は新規作成せず保存を拒否する', () async {
    final update = MockUpdateTripEntryUsecase();
    await expectLater(
      SaveCalendarItineraryItemUsecase(update).execute(
        original,
        const ItineraryItemDto(id: 'deleted', tripId: 'trip', name: '削除済み'),
        isNew: false,
        locations: original.locations!,
      ),
      throwsA(isA<ApplicationValidationException>()),
    );
    verifyZeroInteractions(update);
  });
}
