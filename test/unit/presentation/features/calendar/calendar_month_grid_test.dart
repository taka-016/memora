import 'package:material_ui/material_ui.dart';
import 'package:memora/application/dtos/calendar/calendar_event_dto.dart';
import 'package:memora/application/models/calendar_display_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memora/presentation/features/calendar/calendar_month_grid.dart';
import 'package:memora/presentation/notifiers/calendar/calendar_state.dart';
import 'package:memora/application/dtos/group/group_dto.dart';

Future<void> _pumpGrid(
  WidgetTester tester, {
  DateTime? initialDate,
  CalendarDisplaySettings settings = const CalendarDisplaySettings(),
  TargetPlatform platform = TargetPlatform.android,
  Brightness brightness = Brightness.light,
  Map<DateTime, List<CalendarEventDto>> previewEventsByMonth = const {},
  GroupDto? group,
}) async {
  var state = CalendarState(
    selectedDate: initialDate ?? DateTime(2026, 10, 1),
    previewEventsByMonth: previewEventsByMonth,
    group: group,
  );
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(platform: platform, brightness: brightness),
      home: Scaffold(
        body: StatefulBuilder(
          builder: (context, setState) => CalendarMonthGrid(
            state: state,
            settings: settings,
            onSelectDay: (date) =>
                setState(() => state = state.copyWith(selectedDate: date)),
            onMoveMonth: (offset) => setState(
              () => state = state.copyWith(
                selectedDate: DateTime(
                  state.month.year,
                  state.month.month + offset,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('月表示の旅行の読み上げはグループ名の旅行と案内する', (tester) async {
    await _pumpGrid(
      tester,
      group: const GroupDto(id: 'g', ownerId: 'owner', name: '家族', members: []),
      previewEventsByMonth: {
        DateTime(2026, 10): [
          CalendarEventDto(
            id: 'trip',
            groupId: 'g',
            title: '沖縄旅行',
            labelType: 'group',
            startDateTime: DateTime.utc(2026, 10, 2),
            endDateTime: DateTime.utc(2026, 10, 4),
            isAllDay: true,
            source: CalendarEventSource.trip,
            tripId: 'trip',
          ),
        ],
      },
    );
    expect(find.bySemanticsLabel(RegExp('沖縄旅行、家族の旅行')), findsWidgets);
  });

  testWidgets('同じIDの通常予定と旅程の帯を別々に表示できる', (tester) async {
    final event = CalendarEventDto(
      id: 'same',
      groupId: 'g',
      title: '通常予定',
      startDateTime: DateTime(2026, 10, 2, 8),
      endDateTime: DateTime(2026, 10, 4, 9),
      isAllDay: false,
    );
    await _pumpGrid(
      tester,
      previewEventsByMonth: {
        DateTime(2026, 10): [
          event,
          event.copyWith(
            title: '旅程',
            source: CalendarEventSource.itinerary,
            tripId: 'trip',
            itineraryItemId: 'same',
          ),
        ],
      },
    );
    expect(tester.takeException(), isNull);
    expect(find.text('旅程'), findsWidgets);
    expect(find.text('通常予定'), findsWidgets);
  });

  for (final start in CalendarWeekStart.values) {
    for (final brightness in Brightness.values) {
      testWidgets(
        '前月の予定を表示して選択でき前後月の日付と六曜を薄くする（${start.name}・${brightness.name}）',
        (tester) async {
          await _pumpGrid(
            tester,
            initialDate: DateTime(2028, 1),
            brightness: brightness,
            settings: CalendarDisplaySettings(
              weekStart: start,
              showRokuyo: true,
            ),
            previewEventsByMonth: {
              DateTime(2027, 12): [
                CalendarEventDto(
                  id: 'previous',
                  groupId: 'g',
                  labelId: 'l',
                  title: '前月の通院',
                  startDateTime: DateTime(2027, 12, 31, 9),
                  endDateTime: DateTime(2027, 12, 31, 10),
                  isAllDay: false,
                ),
              ],
            },
          );
          final page = find.byKey(const Key('calendar_month_2028_1'));
          Finder cell(String date) => find.descendant(
            of: page,
            matching: find.byKey(Key('calendar_day_$date')),
          );
          final previous = cell('2027_12_31');
          expect(
            find.descendant(of: previous, matching: find.text('前月の通院')),
            findsOneWidget,
          );
          final muted = brightness == Brightness.dark
              ? const Color(0xFF757575)
              : const Color(0xFFCCCCCC);
          for (final (date, day) in [('2027_12_31', '31'), ('2028_2_1', '1')]) {
            final texts = tester.widgetList<Text>(
              find.descendant(of: cell(date), matching: find.byType(Text)),
            );
            expect(
              texts.firstWhere((text) => text.data == day).style!.color,
              muted,
            );
            expect(
              texts
                  .firstWhere((text) => text.style?.fontSize == 8)
                  .style!
                  .color,
              muted,
            );
          }
          await tester.tap(previous);
          await tester.pump();
          await tester.pump();
          expect(
            find.byKey(const Key('calendar_month_2027_12')),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  for (final start in CalendarWeekStart.values) {
    testWidgets('最終週の翌月の予定を表示して日付を選択できる（${start.name}）', (tester) async {
      await _pumpGrid(
        tester,
        initialDate: DateTime(2026, 12),
        settings: CalendarDisplaySettings(weekStart: start),
        previewEventsByMonth: {
          DateTime(2027, 1): [
            CalendarEventDto(
              id: 'next',
              groupId: 'g',
              labelId: 'l',
              title: '翌月の通院',
              startDateTime: DateTime(2027, 1, 1, 9),
              endDateTime: DateTime(2027, 1, 1, 10),
              isAllDay: false,
            ),
          ],
        },
      );
      final page = find.byKey(const Key('calendar_month_2026_12'));
      final day = find.descendant(
        of: page,
        matching: find.byKey(const Key('calendar_day_2027_1_1')),
      );
      expect(
        find.descendant(of: day, matching: find.text('翌月の通院')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('calendar_day_2026_11_30')), findsOneWidget);
      await tester.tap(day);
      await tester.pump();
      await tester.pump();
      expect(find.byKey(const Key('calendar_month_2027_1')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('祝日は日曜と同じ赤色で表示し六曜を設定で切り替える', (tester) async {
    Future<void> pump(bool showRokuyo) => _pumpGrid(
      tester,
      initialDate: DateTime(2026, 11),
      settings: CalendarDisplaySettings(showRokuyo: showRokuyo),
    );
    Text dayNumber(int day) => tester.widget<Text>(
      find.descendant(
        of: find.byKey(Key('calendar_day_2026_11_$day')),
        matching: find.text('$day'),
      ),
    );
    await pump(false);
    expect(dayNumber(3).style!.color, dayNumber(1).style!.color);
    expect(dayNumber(3).style!.color, const Color(0xFFD32F2F));
    expect(dayNumber(2).style!.color, isNot(dayNumber(3).style!.color));
    expect(find.text('先勝'), findsNothing);
    await pump(true);
    final cell = find.byKey(const Key('calendar_day_2026_11_8'));
    final rokuyo = find.descendant(of: cell, matching: find.text('先勝'));
    expect(rokuyo, findsOneWidget);
    expect(
      tester.widget<Text>(rokuyo).style!.fontSize,
      lessThan(dayNumber(8).style!.fontSize!),
    );
    expect(tester.takeException(), isNull);
    await pump(false);
    expect(find.text('先勝'), findsNothing);
  });

  for (final start in CalendarWeekStart.values) {
    testWidgets('${start.name}始まりでも月初と月末を選択できる', (tester) async {
      await _pumpGrid(
        tester,
        initialDate: DateTime(2026, 11),
        settings: CalendarDisplaySettings(weekStart: start, showRokuyo: true),
      );
      final first = find.byKey(const Key('calendar_day_2026_11_1'));
      final second = find.byKey(const Key('calendar_day_2026_11_2'));
      expect(
        tester.getTopLeft(first).dx < tester.getTopLeft(second).dx,
        start == CalendarWeekStart.sunday,
      );
      await tester.tap(first);
      await tester.pump();
      await tester.tap(find.byKey(const Key('calendar_day_2026_11_30')));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('指を離す前から現在の月と隣の月が同時に見え短いスワイプは元の月へ戻る', (tester) async {
    await _pumpGrid(tester);
    final grid = find.byKey(const Key('calendar_month_grid'));
    final bounds = tester.getRect(grid);
    final gesture = await tester.startGesture(bounds.center);
    await gesture.moveBy(const Offset(-20, 0));
    await tester.pump();
    await gesture.moveBy(Offset(-bounds.width * .2, 0));
    await tester.pump();
    final current = find.byKey(const Key('calendar_month_2026_10'));
    final next = find.byKey(const Key('calendar_month_2026_11'));
    expect(next, findsOneWidget);
    expect(tester.getRect(current).overlaps(bounds), isTrue);
    expect(tester.getRect(next).overlaps(bounds), isTrue);
    await tester.pump(const Duration(milliseconds: 400));
    await gesture.up();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('calendar_day_2026_10_2')));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  for (final direction in [-1, 1]) {
    for (final (distance, switchesMonth) in [(.35, false), (.45, true)]) {
      testWidgets(
        '${switchesMonth ? '幅の4割を超える低速スワイプで切り替わる' : '幅の4割未満の低速スワイプは戻る'}（$direction）',
        (tester) async {
          await _pumpGrid(tester);
          final grid = find.byKey(const Key('calendar_month_grid'));
          final bounds = tester.getRect(grid);
          final gesture = await tester.startGesture(bounds.center);
          await gesture.moveBy(Offset(20.0 * direction, 0));
          await tester.pump();
          await gesture.moveBy(Offset(bounds.width * distance * direction, 0));
          await tester.pump(const Duration(milliseconds: 400));
          await gesture.up();
          await tester.pumpAndSettle();
          final month = switchesMonth ? (direction == -1 ? 11 : 9) : 10;
          final page = find.byKey(Key('calendar_month_2026_$month'));
          expect(page, findsOneWidget);
          expect(tester.getRect(page).contains(bounds.center), isTrue);
          await tester.tap(find.byKey(Key('calendar_day_2026_${month}_2')));
          await tester.pump();
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  for (final (platform, direction) in [
    (TargetPlatform.android, -1),
    (TargetPlatform.iOS, 1),
  ]) {
    testWidgets('軽いスワイプの少ない移動サンプルでも月と選択日が切り替わる（$platform）', (tester) async {
      await _pumpGrid(tester, platform: platform);
      final grid = find.byKey(const Key('calendar_month_grid'));
      final bounds = tester.getRect(grid);
      final gesture = await tester.startGesture(bounds.center);
      await gesture.moveBy(
        Offset(20.0 * direction, 0),
        timeStamp: const Duration(milliseconds: 20),
      );
      await tester.pump(const Duration(milliseconds: 20));
      await gesture.moveBy(
        Offset(40.0 * direction, 0),
        timeStamp: const Duration(milliseconds: 100),
      );
      await tester.pump(const Duration(milliseconds: 80));
      await gesture.up(timeStamp: const Duration(milliseconds: 190));
      await tester.pumpAndSettle();
      final month = direction == -1 ? 11 : 9;
      final page = find.byKey(Key('calendar_month_2026_$month'));
      expect(page, findsOneWidget);
      expect(tester.getRect(page).contains(bounds.center), isTrue);
      await tester.tap(find.byKey(Key('calendar_day_2026_${month}_2')));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('左右へのスワイプ確定後も選択日が表示月と一致する', (tester) async {
    await _pumpGrid(tester);
    final grid = find.byKey(const Key('calendar_month_grid'));
    final bounds = tester.getRect(grid);
    await tester.drag(grid, Offset(-bounds.width * .8, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('calendar_day_2026_11_2')));
    await tester.pump();
    await tester.drag(grid, Offset(bounds.width * .8, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('calendar_day_2026_10_2')));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  for (final direction in [-1, 1]) {
    testWidgets('同じフレーム内で切替境界を往復しても指を戻した月を表示する（$direction）', (tester) async {
      await _pumpGrid(tester);
      final bounds = tester.getRect(
        find.byKey(const Key('calendar_month_grid')),
      );
      final gesture = await tester.startGesture(bounds.center);
      await gesture.moveBy(Offset(20.0 * direction, 0));
      await tester.pump();
      await gesture.moveBy(Offset(bounds.width * .49 * direction, 0));
      await tester.pump();
      await gesture.moveBy(Offset(bounds.width * .02 * direction, 0));
      await gesture.moveBy(Offset(-bounds.width * .22 * direction, 0));
      await tester.pump(const Duration(milliseconds: 400));
      await gesture.up();
      await tester.pumpAndSettle();
      final current = find.byKey(const Key('calendar_month_2026_10'));
      expect(current, findsOneWidget);
      expect(tester.getRect(current).contains(bounds.center), isTrue);
      expect(tester.takeException(), isNull);
    });
  }

  for (final (date, direction) in [
    (DateTime(1), 1),
    (DateTime(9999, 12), -1),
  ]) {
    testWidgets('対応期間の端では範囲外の月へスワイプしない（$date）', (tester) async {
      await _pumpGrid(tester, initialDate: date);
      await tester.drag(
        find.byKey(const Key('calendar_month_grid')),
        Offset(600.0 * direction, 0),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(Key('calendar_day_${date.year}_${date.month}_2')),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  }
}
