import 'package:memora/application/dtos/trip/location_dto.dart';

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:memora/application/dtos/trip/trip_entry_dto.dart';
import 'package:memora/application/dtos/trip/itinerary_item_dto.dart';
import 'package:memora/application/usecases/trip/get_trip_entry_by_id_usecase.dart';
import 'package:memora/application/usecases/trip/save_calendar_itinerary_item_usecase.dart';
import 'package:memora/composition_root/providers/trip_providers.dart';
import 'package:memora/presentation/notifiers/calendar/calendar_itinerary_editor_notifier.dart';

import '../../../../helpers/test_exception.dart';
import 'calendar_itinerary_editor_notifier_test.mocks.dart';

@GenerateNiceMocks([
  MockSpec<GetTripEntryByIdUsecase>(),
  MockSpec<SaveCalendarItineraryItemUsecase>(),
])
void main() {
  test('保存時は入力中に作成して使わなかった場所を除き既存の場所を保持する', () async {
    final get = MockGetTripEntryByIdUsecase();
    final save = MockSaveCalendarItineraryItemUsecase();
    const existing = LocationDto(
      id: 'existing',
      tripId: 'trip',
      groupId: 'g',
      latitude: 1,
      longitude: 1,
    );
    final unused = existing.copyWith(id: 'unused');
    final selected = existing.copyWith(id: 'selected');
    const item = ItineraryItemDto(id: 'item', tripId: 'trip', name: '朝食');
    const trip = TripEntryDto(
      id: 'trip',
      groupId: 'g',
      year: 2026,
      itineraryItems: [item],
      locations: [existing],
    );
    when(get.execute('trip')).thenAnswer((_) async => trip);
    when(
      save.execute(
        any,
        any,
        isNew: anyNamed('isNew'),
        locations: anyNamed('locations'),
      ),
    ).thenAnswer((_) async => trip);
    var owner = 'A';
    String? refreshedOwner;
    final container = ProviderContainer(
      overrides: [
        getTripEntryByIdUsecaseProvider.overrideWithValue(get),
        saveCalendarItineraryItemUsecaseProvider.overrideWithValue(save),
        afterCalendarItinerarySavedProvider.overrideWithValue(() {
          final captured = owner;
          return (_) async {
            refreshedOwner = captured;
          };
        }),
      ],
    );
    addTearDown(container.dispose);
    final provider = calendarItineraryEditorNotifierProvider(
      'g',
      'trip',
      'item',
      DateTime(2026, 12, 2),
    );
    container.listen(provider, (_, _) {});
    await container.pump();
    final notifier = container.read(provider.notifier);
    await notifier.upsertLocation(unused);
    await notifier.upsertLocation(selected);
    when(
      save.execute(
        any,
        any,
        isNew: anyNamed('isNew'),
        locations: anyNamed('locations'),
      ),
    ).thenAnswer((_) async {
      owner = 'B';
      return trip;
    });
    expect(await notifier.save(item.copyWith(locationId: selected.id)), isTrue);
    final locations =
        verify(
              save.execute(
                any,
                any,
                isNew: false,
                locations: captureAnyNamed('locations'),
              ),
            ).captured.single
            as List<LocationDto>;
    expect(locations.map((l) => l.id), ['existing', 'selected']);
    expect(refreshedOwner, 'A');
  });

  test('保存中の二重実行を防ぎ失敗時は入力を維持して再試行する', () async {
    final get = MockGetTripEntryByIdUsecase();
    final save = MockSaveCalendarItineraryItemUsecase();
    const trip = TripEntryDto(
      id: 'trip',
      groupId: 'g',
      year: 2026,
      itineraryItems: [
        ItineraryItemDto(id: 'item', tripId: 'trip', name: '朝食'),
      ],
    );
    when(get.execute('trip')).thenAnswer((_) async => trip);
    final pending = Completer<TripEntryDto>();
    when(
      save.execute(
        any,
        any,
        isNew: anyNamed('isNew'),
        locations: anyNamed('locations'),
      ),
    ).thenAnswer((_) => pending.future);
    var refreshed = 0;
    final container = ProviderContainer(
      overrides: [
        getTripEntryByIdUsecaseProvider.overrideWithValue(get),
        saveCalendarItineraryItemUsecaseProvider.overrideWithValue(save),
        afterCalendarItinerarySavedProvider.overrideWithValue(
          () => (_) async {
            refreshed++;
          },
        ),
      ],
    );
    addTearDown(container.dispose);
    final provider = calendarItineraryEditorNotifierProvider(
      'g',
      'trip',
      'item',
      DateTime(2026, 12, 2),
    );
    container.listen(provider, (_, _) {});
    await container.pump();
    final notifier = container.read(provider.notifier);
    final item = container.read(provider).item!.copyWith(name: '変更後');
    final operation = notifier.save(item);
    expect(await notifier.save(item), isFalse);
    pending.completeError(TestException('競合'));
    expect(await operation, isFalse);
    expect(container.read(provider).item!.name, '変更後');
    expect(container.read(provider).error, isNotEmpty);
    expect(refreshed, 0);
    when(
      save.execute(
        any,
        any,
        isNew: anyNamed('isNew'),
        locations: anyNamed('locations'),
      ),
    ).thenAnswer((_) async => trip);
    expect(await notifier.save(item), isTrue);
    expect(refreshed, 1);
  });

  test('削除済みの旅程は編集用の新規項目に置き換えない', () async {
    final get = MockGetTripEntryByIdUsecase();
    when(get.execute('trip')).thenAnswer(
      (_) async => const TripEntryDto(id: 'trip', groupId: 'g', year: 2026),
    );
    final container = ProviderContainer(
      overrides: [getTripEntryByIdUsecaseProvider.overrideWithValue(get)],
    );
    addTearDown(container.dispose);
    final provider = calendarItineraryEditorNotifierProvider(
      'g',
      'trip',
      'deleted',
      DateTime(2026, 12, 2),
    );
    container.listen(provider, (_, _) {});
    await container.pump();
    expect(container.read(provider).item, isNull);
    expect(container.read(provider).error, isNotEmpty);
  });
}
