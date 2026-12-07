import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/mockito.dart';
import 'package:memora/application/dtos/trip/trip_entry_dto.dart';
import 'package:memora/application/dtos/trip/itinerary_item_dto.dart';
import 'package:memora/application/dtos/calendar/calendar_event_dto.dart';
import 'package:memora/presentation/features/calendar/calendar_screen.dart';
import 'package:memora/presentation/features/calendar/calendar_day_events_sheet.dart';
import 'package:memora/presentation/features/calendar/calendar_event_input_page.dart';
import 'package:memora/presentation/features/trip/trip_edit_modal.dart';

import '../../notifiers/calendar/calendar_itinerary_editor_notifier_test.mocks.dart';
import 'calendar_test_support.dart';

void main() {
  testWidgets('既定グループがなければ旅行追加前にグループ選択を案内する', (tester) async {
    await CalendarTestHarness().pump(tester, noDefaultGroup: true);
    await tester.tap(find.byKey(calendarTestDay2));
    await tester.pump();
    await tester.tap(find.byTooltip('予定を追加'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('旅行を追加'));
    await tester.pump();
    expect(find.text('旅行の保存先グループを選択してください'), findsOneWidget);
    expect(find.byType(TripEditModal), findsNothing);
  });

  testWidgets('予定一覧の旅行はグループ名の旅行と表示し旅行編集を開く', (tester) async {
    final trip = MockGetTripEntryByIdUsecase();
    when(trip.execute('trip')).thenAnswer(
      (_) async => TripEntryDto(
        id: 'trip',
        groupId: 'g1',
        year: 2026,
        name: '沖縄旅行',
        startDate: DateTime(2026, 10, 2),
        endDate: DateTime(2026, 10, 3),
      ),
    );
    final harness = CalendarTestHarness();
    harness.savedEvents.add(
      CalendarEventDto(
        id: 'trip',
        groupId: 'g1',
        title: '沖縄旅行',
        startDateTime: DateTime.utc(2026, 10, 2),
        endDateTime: DateTime.utc(2026, 10, 4),
        isAllDay: true,
        labelType: 'group',
        source: CalendarEventSource.trip,
        tripId: 'trip',
      ),
    );
    await harness.pump(tester, trip: trip);
    await tester.tap(find.byKey(calendarTestDay2));
    await tester.pump();
    await tester.tap(find.byKey(calendarTestDay2));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.widgetWithText(ListTile, '沖縄旅行'),
        matching: find.text('家族の旅行'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.widgetWithText(ListTile, '沖縄旅行'));
    await tester.pumpAndSettle();
    expect(find.byType(TripEditModal), findsOneWidget);
  });

  testWidgets('予定一覧の旅行が見つからないときに一覧上でエラーを表示する', (tester) async {
    final trip = MockGetTripEntryByIdUsecase();
    when(trip.execute('trip')).thenAnswer((_) async => null);
    final harness = CalendarTestHarness();
    harness.savedEvents.add(
      CalendarEventDto(
        id: 'trip',
        groupId: 'g1',
        title: '沖縄旅行',
        startDateTime: DateTime.utc(2026, 10, 2),
        endDateTime: DateTime.utc(2026, 10, 4),
        isAllDay: true,
        labelType: 'group',
        source: CalendarEventSource.trip,
        tripId: 'trip',
      ),
    );
    await harness.pump(tester, trip: trip);
    await tester.tap(find.byKey(calendarTestDay2));
    await tester.pump();
    await tester.tap(find.byKey(calendarTestDay2));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, '沖縄旅行'));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(CalendarDayEventsSheet),
        matching: find.text('指定された旅行が見つかりませんでした'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('ウィジェットの旅行指定で旅行編集を直接開く', (tester) async {
    final trip = MockGetTripEntryByIdUsecase();
    when(trip.execute('trip')).thenAnswer(
      (_) async =>
          TripEntryDto(id: 'trip', groupId: 'g1', year: 2026, name: '沖縄旅行'),
    );
    await CalendarTestHarness().pump(
      tester,
      trip: trip,
      calendar: CalendarScreen(
        initialEventGroupId: 'g1',
        initialDate: DateTime(2026, 10, 2),
        initialTripId: 'trip',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(TripEditModal), findsOneWidget);
  });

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
  testWidgets('予定の追加から旅行追加画面を開きキャンセルで入力中の予定を保持する', (tester) async {
    final harness = CalendarTestHarness();
    await harness.pump(tester);
    await calendarTapVisible(tester, find.byKey(calendarTestDay2));
    await tester.pump();
    await tester.tap(find.byTooltip('予定を追加'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'タイトル'), '入力途中');
    await tester.tap(find.byTooltip('旅行を追加'));
    await tester.pumpAndSettle();
    expect(find.byType(TripEditModal), findsOneWidget);
    expect(find.byTooltip('旅程を追加'), findsNothing);
    await tester.tap(find.text('キャンセル').last);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(TextFormField, '入力途中'), findsOneWidget);
    expect(find.byType(CalendarEventInputPage), findsOneWidget);
    verifyZeroInteractions(harness.create);
  });

  testWidgets('選択日の予定追加から開く旅行の開始日と終了日は選択日になる', (tester) async {
    await CalendarTestHarness().pump(tester);
    await calendarTapVisible(tester, find.byKey(calendarTestDay2));
    await tester.pump();
    await tester.tap(find.byTooltip('予定を追加'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('旅行を追加'));
    await tester.pumpAndSettle();

    expect(find.byType(TripEditModal), findsOneWidget);
    expect(find.text('2026/10/02'), findsNWidgets(2));
    expect(find.byTooltip('旅行開始日をクリア'), findsOneWidget);
    expect(find.byTooltip('旅行終了日をクリア'), findsOneWidget);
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
