import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memora/application/dtos/calendar/calendar_event_dto.dart';
import 'package:memora/application/usecases/calendar/change_calendar_recurrence_usecase.dart';
import 'package:mockito/mockito.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'calendar_test_support.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  testWidgets('終日の最終日を開始日前にした場合は保存せず修正を求める', (tester) async {
    final harness = CalendarTestHarness();
    await harness.pump(tester);
    await calendarTapVisible(tester, find.byKey(calendarTestDay2));
    await tester.pump();
    await calendarTapVisible(tester, find.byTooltip('予定を追加'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.enterText(find.widgetWithText(TextFormField, 'タイトル'), '予定');
    tester.testTextInput.hide();
    await tester.pump();
    await tester.ensureVisible(find.text('終了日: 2026/10/2'));
    await calendarTapVisible(tester, find.text('終了日: 2026/10/2'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await calendarTapVisible(tester, find.byKey(const Key('date_header')));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('date_field')), '20261001');
    await calendarTapVisible(tester, find.text('確定'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await calendarTapVisible(tester, find.text('作成'));
    await tester.pump();
    expect(find.text('終了日時は開始日時以降にしてください'), findsOneWidget);
    expect(harness.savedEvents, isEmpty);
  });
  for (final move in [false, true]) {
    testWidgets('月末補正回の同日確定は基準維持し個別移動は終了条件外も許可する（$move）', (tester) async {
      final source = calendarTestEvent('e', '月末の予定').copyWith(
        isAllDay: true,
        startDateTime: DateTime.utc(2026, 1, 31),
        endDateTime: DateTime.utc(2026, 2, 1),
        recurrenceRule: 'FREQ=MONTHLY;BYMONTHDAY=31;UNTIL=20260228',
      );
      final harness = CalendarTestHarness()..savedEvents.add(source);
      await harness.pump(tester, now: DateTime(2026, 2, 1));
      final day = find.byKey(const Key('calendar_day_2026_2_28'));
      await calendarTapVisible(
        tester,
        find.descendant(of: day, matching: find.text('28')),
      );
      await tester.pump();
      await calendarTapVisible(
        tester,
        find.descendant(of: day, matching: find.text('28')),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await calendarTapVisible(tester, find.widgetWithText(ListTile, '月末の予定'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await editCalendarTestEvent(tester);
      await calendarTapVisible(tester, find.text('開始日: 2026/2/28'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await calendarTapVisible(tester, find.byKey(const Key('date_header')));
      await tester.pump();
      await tester.enterText(
        find.byKey(const Key('date_field')),
        move ? '20260301' : '20260228',
      );
      await calendarTapVisible(tester, find.text('確定'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      if (!move) expect(find.text('毎月の31日、2026/2/28まで'), findsOneWidget);
      await calendarTapVisible(tester, find.text('保存'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      if (!move) {
        await calendarTapVisible(tester, find.text('すべての予定'));
        await tester.pump();
      }
      await calendarTapVisible(tester, find.widgetWithText(FilledButton, '保存'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      final saved =
          verify(
                harness.changeRecurrence.execute(
                  any,
                  any,
                  move ? CalendarChangeScope.only : CalendarChangeScope.all,
                  changes: captureAnyNamed('changes'),
                ),
              ).captured.single
              as CalendarEventDto;
      expect(saved.recurrenceRule, source.recurrenceRule);
    });
  }
  testWidgets('繰り返し設定後の開始日変更で繰り返しの要約が更新される', (tester) async {
    tester.view.physicalSize = const Size(900, 1400);
    addTearDown(tester.view.resetPhysicalSize);
    final harness = CalendarTestHarness();
    await harness.pump(tester);
    await calendarTapVisible(tester, find.byKey(calendarTestDay2));
    await tester.pump();
    await calendarTapVisible(tester, find.byTooltip('予定を追加'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.enterText(find.widgetWithText(TextFormField, 'タイトル'), '定例');
    await tester.ensureVisible(find.text('繰り返さない'));
    await calendarTapVisible(tester, find.text('繰り返さない'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await calendarTapVisible(tester, find.text('毎月').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    tester.testTextInput.hide();
    await tester.pump();
    await tester.ensureVisible(find.text('開始日: 2026/10/2'));
    await calendarTapVisible(tester, find.text('開始日: 2026/10/2'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await calendarTapVisible(tester, find.byKey(const Key('date_header')));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('date_field')), '20261010');
    await calendarTapVisible(tester, find.text('確定'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('毎月の10日'), findsOneWidget);
  });

  testWidgets('開始日を変更すると連動した終了日が表示される', (tester) async {
    final harness = CalendarTestHarness()
      ..savedEvents.add(
        calendarTestEvent('e', '複数日の予定').copyWith(
          isAllDay: true,
          startDateTime: DateTime.utc(2026, 10, 2),
          endDateTime: DateTime.utc(2026, 10, 5),
        ),
      );
    await harness.pump(tester);
    await calendarTapVisible(tester, find.byKey(calendarTestDay2));
    await tester.pump();
    await calendarTapVisible(tester, find.byKey(calendarTestDay2));
    await tester.pumpAndSettle();
    await calendarTapVisible(tester, find.widgetWithText(ListTile, '複数日の予定'));
    await tester.pumpAndSettle();
    await editCalendarTestEvent(tester);

    expect(find.text('終了日: 2026/10/4'), findsOneWidget);
    await calendarTapVisible(tester, find.text('開始日: 2026/10/2'));
    await tester.pumpAndSettle();
    await calendarTapVisible(tester, find.byKey(const Key('date_header')));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('date_field')), '20261101');
    await calendarTapVisible(tester, find.text('確定'));
    await tester.pumpAndSettle();

    expect(find.text('開始日: 2026/11/1'), findsOneWidget);
    expect(find.text('終了日: 2026/11/3'), findsOneWidget);
  });
}
