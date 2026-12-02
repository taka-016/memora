import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/mockito.dart';
import 'package:memora/application/dtos/trip/trip_entry_dto.dart';
import 'package:memora/application/dtos/trip/itinerary_item_dto.dart';
import 'package:memora/application/dtos/calendar/calendar_event_dto.dart';
import 'package:memora/presentation/features/calendar/calendar_screen.dart';
import 'package:memora/presentation/features/calendar/calendar_event_input_page.dart';

import '../../notifiers/calendar/calendar_itinerary_editor_notifier_test.mocks.dart';
import '../../notifiers/calendar/calendar_trip_selection_notifier_test.mocks.dart';
import 'calendar_test_support.dart';

void main() {
  testWidgets('表示中のカレンダーへ旅程の指定が届いた場合も編集を開く', (tester) async {
    final trip = MockGetTripEntryByIdUsecase();
    when(trip.execute('trip')).thenAnswer(
      (_) async => TripEntryDto(
        id: 'trip',
        groupId: 'g1',
        year: 2026,
        itineraryItems: [
          ItineraryItemDto(
            id: 'item',
            tripId: 'trip',
            name: '朝食',
            startDateTime: DateTime(2026, 10, 2, 8),
            endDateTime: DateTime(2026, 10, 2, 9),
          ),
        ],
      ),
    );
    final harness = CalendarTestHarness();
    await harness.pump(
      tester,
      trip: trip,
      calendar: CalendarScreen(
        initialEventGroupId: 'g1',
        initialDate: DateTime(2026, 10, 2),
      ),
    );
    await tester.pumpAndSettle();
    await harness.pump(
      tester,
      trip: trip,
      calendar: CalendarScreen(
        initialEventGroupId: 'g1',
        initialDate: DateTime(2026, 10, 2),
        initialTripId: 'trip',
        initialItineraryItemId: 'item',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('旅程を編集'), findsOneWidget);
  });

  testWidgets('旅程編集を閉じる前に変更破棄を確認し編集を続けられる', (tester) async {
    final trip = MockGetTripEntryByIdUsecase();
    when(trip.execute('trip')).thenAnswer(
      (_) async => TripEntryDto(
        id: 'trip',
        groupId: 'g1',
        year: 2026,
        itineraryItems: [
          ItineraryItemDto(
            id: 'item',
            tripId: 'trip',
            name: '朝食',
            startDateTime: DateTime(2026, 10, 2, 8),
            endDateTime: DateTime(2026, 10, 2, 9),
          ),
        ],
      ),
    );
    await CalendarTestHarness().pump(
      tester,
      trip: trip,
      calendar: CalendarScreen(
        initialEventGroupId: 'g1',
        initialDate: DateTime(2026, 10, 2),
        initialTripId: 'trip',
        initialItineraryItemId: 'item',
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('itinerary_edit_name_field')),
      '変更途中',
    );
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('変更内容の確認'), findsOneWidget);
    await tester.tap(find.text('編集を続ける'));
    await tester.pumpAndSettle();
    expect(find.text('変更途中'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('破棄する'));
    await tester.pumpAndSettle();
    expect(find.text('旅程を編集'), findsNothing);
  });
  testWidgets('ウィジェットの旅程指定で日付のカレンダーから直接編集を開く', (tester) async {
    final trip = MockGetTripEntryByIdUsecase();
    when(trip.execute('trip')).thenAnswer(
      (_) async => TripEntryDto(
        id: 'trip',
        groupId: 'g1',
        year: 2026,
        itineraryItems: [
          ItineraryItemDto(
            id: 'item',
            tripId: 'trip',
            name: '朝食',
            startDateTime: DateTime(2026, 10, 2, 8),
            endDateTime: DateTime(2026, 10, 2, 9),
          ),
        ],
      ),
    );
    await CalendarTestHarness().pump(
      tester,
      trip: trip,
      calendar: CalendarScreen(
        initialEventGroupId: 'g1',
        initialDate: DateTime(2026, 10, 2),
        initialTripId: 'trip',
        initialItineraryItemId: 'item',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('旅程を編集'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('calendar_screen')), findsOneWidget);
  });
  testWidgets('旅行一覧を開いた時だけ取得しキャンセルで入力中の予定と選択日を保持する', (tester) async {
    final trips = MockGetTripEntriesUsecase();
    final trip = MockGetTripEntryByIdUsecase();
    const original = TripEntryDto(
      id: 'trip',
      groupId: 'g1',
      year: 2026,
      name: '沖縄旅行',
    );
    when(trips.execute('g1', 2026)).thenAnswer((_) async => [original]);
    when(trip.execute('trip')).thenAnswer((_) async => original);
    final harness = CalendarTestHarness();
    await harness.pump(tester, trips: trips, trip: trip);
    verifyZeroInteractions(trips);
    await calendarTapVisible(tester, find.byKey(calendarTestDay2));
    await tester.pump();
    await tester.tap(find.byTooltip('予定を追加'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'タイトル'), '入力途中');
    verifyZeroInteractions(trips);
    await tester.tap(find.byTooltip('旅程を追加'));
    await tester.pumpAndSettle();
    expect(find.text('沖縄旅行'), findsOneWidget);
    expect(find.text('家族'), findsOneWidget);
    await tester.tap(find.widgetWithText(ListTile, '沖縄旅行'));
    await tester.pumpAndSettle();
    expect(find.text('旅程を追加'), findsOneWidget);
    expect(find.text('2026/10/02'), findsOneWidget);
    await tester.tap(find.text('キャンセル').last);
    await tester.pumpAndSettle();
    expect(find.text('沖縄旅行'), findsOneWidget);
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextFormField, '入力途中'), findsOneWidget);
    expect(find.byType(CalendarEventInputPage), findsOneWidget);
    verifyZeroInteractions(harness.create);
  });

  testWidgets('予定リストで旅程をグループ名の旅程と表示し直接編集して保存する', (tester) async {
    final trip = MockGetTripEntryByIdUsecase();
    final save = MockSaveCalendarItineraryItemUsecase();
    final item = ItineraryItemDto(
      id: 'item',
      tripId: 'trip',
      name: '朝食',
      startDateTime: DateTime(2026, 10, 2, 8),
      endDateTime: DateTime(2026, 10, 2, 9),
    );
    when(trip.execute('trip')).thenAnswer(
      (_) async => TripEntryDto(
        id: 'trip',
        groupId: 'g1',
        year: 2026,
        itineraryItems: [item],
      ),
    );
    final harness = CalendarTestHarness();
    harness.savedEvents.add(
      calendarTestEvent('item', '朝食').copyWith(
        labelType: 'group',
        source: CalendarEventSource.itinerary,
        tripId: 'trip',
        itineraryItemId: 'item',
      ),
    );
    harness.savedEvents.add(
      calendarTestEvent('event', '通常の予定').copyWith(labelType: 'group'),
    );
    await harness.pump(tester, trip: trip, saveItinerary: save);
    await tester.tap(find.byKey(calendarTestDay2));
    await tester.pump();
    await tester.tap(find.byKey(calendarTestDay2));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.widgetWithText(ListTile, '朝食'),
        matching: find.text('家族の旅程'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.widgetWithText(ListTile, '通常の予定'),
        matching: find.text('家族の予定'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.widgetWithText(ListTile, '朝食'));
    await tester.pumpAndSettle();
    expect(find.text('旅程を編集'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('itinerary_edit_name_field')),
      '朝食変更',
    );
    await tester.ensureVisible(find.widgetWithText(ElevatedButton, '保存'));
    await tester.tap(find.widgetWithText(ElevatedButton, '保存'));
    await tester.pumpAndSettle();
    verify(
      save.execute(
        any,
        argThat(isA<ItineraryItemDto>().having((v) => v.name, '名前', '朝食変更')),
        isNew: false,
        locations: anyNamed('locations'),
      ),
    ).called(1);
    verifyZeroInteractions(harness.update);
  });
}
