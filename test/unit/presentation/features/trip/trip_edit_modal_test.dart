import 'dart:async';

import 'package:memora/presentation/shared/map_views/placeholder_map_view_builder.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:memora/application/dtos/trip/itinerary_item_dto.dart';
import 'package:memora/application/dtos/trip/location_dto.dart';
import 'package:memora/application/dtos/trip/trip_entry_dto.dart';
import 'package:memora/application/dtos/trip/task_dto.dart';
import 'package:memora/presentation/features/trip/trip_edit_modal.dart';

Widget _createApp({required Widget child}) {
  return ProviderScope(
    child: MaterialApp(home: Scaffold(body: child)),
  );
}

Widget _createDialogApp({
  TripEntryDto? tripEntry,
  required Future<bool> Function(TripEntryDto tripEntry) onSave,
}) {
  return ProviderScope(
    child: MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: ElevatedButton(
            onPressed: () => showDialog<void>(
              context: context,
              barrierDismissible: false,
              builder: (_) => TripEditModal(
                groupId: 'test-group-id',
                groupMembers: const [],
                tripEntry: tripEntry,
                year: 2024,
                onSave: onSave,
                mapViewBuilder: const PlaceholderMapViewBuilder(),
              ),
            ),
            child: const Text('モーダルを開く'),
          ),
        ),
      ),
    ),
  );
}

void main() {
  group('TripEditModal', () {
    testWidgets('旅行編集ダイアログは上端を固定してキーボードの高さに追従する', (tester) async {
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpWidget(_createDialogApp(onSave: (_) async => true));
      await tester.tap(find.text('モーダルを開く'));
      await tester.pumpAndSettle();
      final tasksButton = find.widgetWithText(ElevatedButton, 'タスク');
      await tester.ensureVisible(tasksButton);
      await tester.tap(tasksButton);
      await tester.pumpAndSettle();

      final taskView = find.byKey(const Key('task_view_root'));
      final before = tester.getRect(taskView);
      await tester.tap(find.byKey(const Key('task_name_field')));
      tester.view.viewInsets = const FakeViewPadding(bottom: 240);
      await tester.pump();

      final withKeyboard = tester.getRect(taskView);
      expect(withKeyboard.top, before.top);
      expect(withKeyboard.bottom, lessThan(before.bottom));
      expect(
        find.byKey(const Key('task_name_field')).hitTestable(),
        findsOneWidget,
      );
    });

    testWidgets('タスク追加は旅行の下書きと分けて即時保存され、次の保存にバージョンを引き継ぐ', (tester) async {
      final saved = <TripEntryDto>[];
      await tester.pumpWidget(
        _createDialogApp(
          tripEntry: const TripEntryDto(
            version: 3,
            id: 'trip-1',
            groupId: 'test-group-id',
            year: 2024,
            name: '沖縄旅行',
          ),
          onSave: (trip) async {
            saved.add(trip);
            return true;
          },
        ),
      );
      await tester.tap(find.text('モーダルを開く'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, '沖縄旅行'),
        '旅行名の下書き',
      );
      final tasksButton = find.widgetWithText(ElevatedButton, 'タスク');
      await tester.ensureVisible(tasksButton);
      await tester.tap(tasksButton);
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('task_name_field')), 'ホテル予約');
      await tester.tap(find.text('追加'));
      await tester.pumpAndSettle();

      expect(saved.single.name, '沖縄旅行');
      expect(saved.single.tasks!.single.name, 'ホテル予約');
      expect(saved.single.version, 3);

      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      await tester.tap(find.text('更新'));
      await tester.pumpAndSettle();

      expect(saved.last.name, '旅行名の下書き');
      expect(saved.last.tasks!.single.name, 'ホテル予約');
      expect(saved.last.version, 4);
    });

    testWidgets('旅程項目の追加は旅行の下書きと分けて即時保存され、次の保存にバージョンを引き継ぐ', (tester) async {
      final saved = <TripEntryDto>[];
      await tester.pumpWidget(
        _createDialogApp(
          tripEntry: const TripEntryDto(
            version: 3,
            id: 'trip-1',
            groupId: 'test-group-id',
            year: 2024,
            name: '沖縄旅行',
          ),
          onSave: (trip) async {
            saved.add(trip);
            return true;
          },
        ),
      );
      await tester.tap(find.text('モーダルを開く'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, '沖縄旅行'),
        '旅行名の下書き',
      );
      final itineraryButton = find.widgetWithText(ElevatedButton, '旅程');
      await tester.ensureVisible(itineraryButton);
      await tester.tap(itineraryButton);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('itinerary_name_field')),
        '朝食',
      );
      await tester.tap(find.text('追加'));
      await tester.pumpAndSettle();

      expect(saved.single.name, '沖縄旅行');
      expect(saved.single.itineraryItems!.single.name, '朝食');
      expect(saved.single.version, 3);

      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      await tester.tap(find.text('更新'));
      await tester.pumpAndSettle();

      expect(saved.last.name, '旅行名の下書き');
      expect(saved.last.itineraryItems!.single.name, '朝食');
      expect(saved.last.version, 4);
    });

    testWidgets('旅程項目の訪問場所を解除する保存に失敗しても、入力を保持して再試行できる', (tester) async {
      const location = LocationDto(
        id: 'location-1',
        tripId: 'trip-1',
        groupId: 'test-group-id',
        name: '首里城',
        latitude: 26.217,
        longitude: 127.719,
      );
      final saves = <TripEntryDto>[];
      final firstSave = Completer<bool>();
      await tester.pumpWidget(
        _createDialogApp(
          tripEntry: const TripEntryDto(
            id: 'trip-1',
            version: 3,
            groupId: 'test-group-id',
            year: 2024,
            locations: [location],
            itineraryItems: [
              ItineraryItemDto(
                id: 'item-1',
                tripId: 'trip-1',
                name: '観光',
                locationId: 'location-1',
                location: location,
              ),
            ],
          ),
          onSave: (trip) async {
            saves.add(trip);
            return saves.length == 1 ? firstSave.future : true;
          },
        ),
      );
      await tester.tap(find.text('モーダルを開く'));
      await tester.pumpAndSettle();
      final itineraryButton = find.widgetWithText(ElevatedButton, '旅程');
      await tester.ensureVisible(itineraryButton);
      await tester.tap(itineraryButton);
      await tester.pumpAndSettle();
      await tester.tap(find.text('観光'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(OutlinedButton, '指定を解除'));
      final saveButton = find.widgetWithText(ElevatedButton, '保存');
      await tester.ensureVisible(saveButton);
      await tester.tap(saveButton);
      await tester.pump();

      final locationButton = find.widgetWithText(ElevatedButton, '場所を指定');
      await tester.ensureVisible(locationButton);
      expect(locationButton.hitTestable(), findsNothing);
      final memoInput = find.descendant(
        of: find.byKey(const Key('itinerary_edit_memo_field')),
        matching: find.byType(EditableText),
      );
      expect(
        tester.widget<EditableText>(memoInput).focusNode.canRequestFocus,
        isFalse,
      );
      final sheet = find.byKey(const Key('itinerary_edit_bottom_sheet'));
      await tester.flingFrom(
        tester.getRect(sheet).topCenter + const Offset(0, 12),
        const Offset(0, 240),
        1200,
      );
      await tester.pumpAndSettle();
      expect(sheet, findsOneWidget);

      firstSave.complete(false);
      await tester.pumpAndSettle();

      expect(saveButton, findsOneWidget);
      expect(find.textContaining('旅程の保存を実行できませんでした'), findsOneWidget);
      expect(saves.single.locations, isEmpty);
      expect(saves.single.itineraryItems!.single.locationId, isNull);

      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      expect(saveButton, findsNothing);
      expect(saves.last.version, 3);
      expect(saves.last.locations, isEmpty);
      expect(saves.last.itineraryItems!.single.locationId, isNull);
    });

    testWidgets('旅行の作成待ちにはタスク管理を開いたり作成を再実行したりできない', (tester) async {
      final saving = Completer<bool>();
      var saveCount = 0;
      await tester.pumpWidget(
        _createDialogApp(
          onSave: (_) {
            saveCount++;
            return saving.future;
          },
        ),
      );
      await tester.tap(find.text('モーダルを開く'));
      await tester.pumpAndSettle();
      final tasksButton = find.widgetWithText(ElevatedButton, 'タスク');
      await tester.ensureVisible(tasksButton);
      await tester.tap(find.text('作成'));
      await tester.pump();

      await tester.tap(find.text('作成'));
      await tester.tap(tasksButton, warnIfMissed: false);
      await tester.pump();

      expect(saveCount, 1);
      expect(find.byKey(const Key('task_view_root')), findsNothing);
      saving.complete(true);
      await tester.pumpAndSettle();
      expect(find.byType(TripEditModal), findsNothing);
    });

    testWidgets('タスク保存の応答がなくても旅行編集を閉じられる', (tester) async {
      final saving = Completer<bool>();
      var saveStarted = false;
      await tester.pumpWidget(
        _createDialogApp(
          tripEntry: const TripEntryDto(
            version: 1,
            id: 'trip-1',
            groupId: 'test-group-id',
            year: 2024,
          ),
          onSave: (_) {
            saveStarted = true;
            return saving.future;
          },
        ),
      );
      await tester.tap(find.text('モーダルを開く'));
      await tester.pumpAndSettle();
      final tasksButton = find.widgetWithText(ElevatedButton, 'タスク');
      await tester.ensureVisible(tasksButton);
      await tester.tap(tasksButton);
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('task_name_field')), 'ホテル予約');
      await tester.tap(find.text('追加'));
      await tester.pump();
      expect(saveStarted, isTrue);

      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      expect(find.byType(TripEditModal), findsNothing);
      saving.complete(true);
      await tester.pump();
      expect(tester.takeException(), isNull);
    });

    testWidgets('保存待ちにタスク編集シートを閉じても旅行編集は閉じない', (tester) async {
      final saving = Completer<bool>();
      await tester.pumpWidget(
        _createDialogApp(
          tripEntry: TripEntryDto(
            version: 1,
            id: 'trip-1',
            groupId: 'test-group-id',
            year: 2024,
            tasks: [
              TaskDto(
                id: 'task-1',
                tripId: 'trip-1',
                orderIndex: 0,
                name: 'ホテル予約',
                isCompleted: false,
              ),
            ],
          ),
          onSave: (_) => saving.future,
        ),
      );
      await tester.tap(find.text('モーダルを開く'));
      await tester.pumpAndSettle();
      final tasksButton = find.widgetWithText(ElevatedButton, 'タスク');
      await tester.ensureVisible(tasksButton);
      await tester.tap(tasksButton);
      await tester.pumpAndSettle();
      await tester.tap(find.text('ホテル予約'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('保存'));
      await tester.pump();

      await tester.binding.handlePopRoute();
      await tester.pump();
      saving.complete(true);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('task_view_root')), findsOneWidget);
      expect(find.byKey(const Key('task_edit_bottom_sheet')), findsNothing);
    });

    testWidgets('編集モードで既存旅行の情報がフォームに表示されること', (tester) async {
      final tripEntry = TripEntryDto(
        id: 'test-trip-id',
        groupId: 'test-group-id',
        year: 2024,
        name: 'テスト旅行',
        startDate: DateTime(2024, 1, 1),
        endDate: DateTime(2024, 1, 3),
        memo: 'テストメモ',
      );

      await tester.pumpWidget(
        _createApp(
          child: TripEditModal(
            groupId: 'test-group-id',
            groupMembers: const [],
            tripEntry: tripEntry,
            onSave: (tripEntry) async => true,
            mapViewBuilder: const PlaceholderMapViewBuilder(),
          ),
        ),
      );

      expect(find.text('旅行編集'), findsOneWidget);
      expect(find.text('テスト旅行'), findsOneWidget);
      expect(find.text('テストメモ'), findsOneWidget);
    });

    testWidgets('旅行編集画面に訪問場所ボタンを表示すること', (tester) async {
      await tester.pumpWidget(
        _createApp(
          child: TripEditModal(
            groupId: 'test-group-id',
            groupMembers: const [],
            onSave: (tripEntry) async => true,
            mapViewBuilder: const PlaceholderMapViewBuilder(),
          ),
        ),
      );

      expect(find.widgetWithText(ElevatedButton, '訪問場所'), findsOneWidget);
    });

    testWidgets('旅程ボタンをタップで旅程画面が表示され閉じると旅行編集へ戻ること', (tester) async {
      await tester.pumpWidget(
        _createApp(
          child: TripEditModal(
            groupId: 'test-group-id',
            groupMembers: const [],
            tripEntry: TripEntryDto(
              id: 'trip-1',
              groupId: 'test-group-id',
              year: 2024,
              itineraryItems: [
                ItineraryItemDto(
                  id: 'item-1',
                  tripId: 'trip-1',
                  name: '朝食',
                  startDateTime: DateTime(2024, 1, 2, 8),
                  endDateTime: DateTime(2024, 1, 2, 9),
                  memo: 'ホテルで朝食',
                ),
              ],
            ),
            onSave: (tripEntry) async => true,
            mapViewBuilder: const PlaceholderMapViewBuilder(),
          ),
        ),
      );

      final itineraryButton = find.widgetWithText(ElevatedButton, '旅程');
      await tester.ensureVisible(itineraryButton);
      await tester.tap(itineraryButton);
      await tester.pumpAndSettle();

      expect(find.text('旅程'), findsOneWidget);
      expect(find.text('朝食'), findsOneWidget);
      expect(find.text('08:00 - 09:00'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      expect(find.text('旅行編集'), findsOneWidget);
      expect(find.text('更新'), findsOneWidget);
    });

    testWidgets('入力した旅行情報を保存できること', (tester) async {
      TripEntryDto? savedTripEntry;
      Future<bool> saveTripEntry(TripEntryDto tripEntry) async {
        savedTripEntry = tripEntry;
        return true;
      }

      await tester.pumpWidget(
        _createApp(
          child: TripEditModal(
            groupId: 'test-group-id',
            groupMembers: const [],
            year: 2024,
            onSave: saveTripEntry,
            mapViewBuilder: const PlaceholderMapViewBuilder(),
          ),
        ),
      );

      await tester.enterText(find.widgetWithText(TextFormField, '旅行名'), '沖縄旅行');
      await tester.enterText(find.widgetWithText(TextFormField, 'メモ'), '家族旅行');
      await tester.tap(find.text('作成'));
      await tester.pumpAndSettle();

      expect(savedTripEntry, isNotNull);
      expect(savedTripEntry!.name, '沖縄旅行');
      expect(savedTripEntry!.memo, '家族旅行');
    });

    testWidgets('新規作成が実行されなかった場合はモーダルを閉じず入力を保持すること', (tester) async {
      var saveCallCount = 0;
      await tester.pumpWidget(
        _createDialogApp(
          onSave: (tripEntry) async {
            saveCallCount++;
            return false;
          },
        ),
      );
      await tester.tap(find.text('モーダルを開く'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, '旅行名'),
        '編集中の旅行',
      );
      await tester.tap(find.text('作成'));
      await tester.pumpAndSettle();

      expect(saveCallCount, 1);
      expect(find.text('旅行新規作成'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, '編集中の旅行'), findsOneWidget);
      expect(find.text('保存を実行できませんでした。しばらくしてからもう一度お試しください'), findsOneWidget);
    });

    testWidgets('更新が実行されなかった場合はモーダルを閉じず入力を保持すること', (tester) async {
      var saveCallCount = 0;
      await tester.pumpWidget(
        _createDialogApp(
          tripEntry: TripEntryDto(
            id: 'trip-1',
            version: 7,
            groupId: 'test-group-id',
            year: 2024,
            name: 'テスト旅行',
          ),
          onSave: (tripEntry) async {
            saveCallCount++;
            expect(tripEntry.version, 7);
            return false;
          },
        ),
      );
      await tester.tap(find.text('モーダルを開く'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'テスト旅行'),
        '編集中のテスト旅行',
      );
      await tester.tap(find.text('更新'));
      await tester.pumpAndSettle();

      expect(saveCallCount, 1);
      expect(find.text('旅行編集'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, '編集中のテスト旅行'), findsOneWidget);
      expect(find.text('保存を実行できませんでした。しばらくしてからもう一度お試しください'), findsOneWidget);
    });
  });
}
