import 'package:memora/presentation/shared/inputs/time_zone_selector.dart';
import 'package:flutter/services.dart' show MethodChannel;
import 'package:memora/presentation/shared/dialogs/custom_date_picker_dialog.dart';
import 'package:memora/domain/entities/calendar/calendar_event_override.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:memora/application/dtos/calendar/calendar_event_dto.dart';
import 'package:memora/application/usecases/calendar/change_calendar_recurrence_usecase.dart';
import 'package:memora/application/services/calendar/calendar_recurrence_settings.dart';
import 'package:memora/presentation/features/calendar/calendar_recurrence_dialog.dart';

import 'calendar_test_support.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  testWidgets('端末がUTCでも未設定を選んで地域指定を解除できる', (tester) async {
    String? zone = 'Asia/Tokyo';
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TimeZoneSelector(
            label: '開始タイムゾーン',
            zone: zone,
            deviceZone: 'UTC',
            onChanged: (value) => zone = value,
          ),
        ),
      ),
    );
    await tester.tap(find.byTooltip('開始タイムゾーンを編集'));
    await tester.pumpAndSettle();
    expect(find.text('UTC'), findsNothing);
    await tester.tap(find.text('未設定'));
    await tester.pumpAndSettle();
    expect(zone, isNull);
  });

  for (final isWeekday in [true, false]) {
    testWidgets('平日プリセットの表示は開始日の区分に従う（平日: $isWeekday）', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => showCalendarRecurrencePicker(
                context,
                const CalendarRecurrenceSettings(),
                DateTime(2026, 10, isWeekday ? 9 : 10, 9),
              ),
              child: const Text('設定'),
            ),
          ),
        ),
      );
      await calendarTapVisible(tester, find.text('設定'));
      await tester.pumpAndSettle();
      expect(find.text('毎日'), findsOneWidget);
      expect(find.text('平日（月〜金）'), isWeekday ? findsOneWidget : findsNothing);
    });
  }
  testWidgets('予定入力からカスタムの複数曜日・間隔・回数を確認して保存できる', (tester) async {
    final harness = CalendarTestHarness();
    await harness.pump(tester);
    await calendarTapVisible(tester, find.byTooltip('予定を追加'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.enterText(find.widgetWithText(TextFormField, 'タイトル'), '定例');
    await tester.ensureVisible(find.text('繰り返さない'));
    await calendarTapVisible(tester, find.text('繰り返さない'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await calendarTapVisible(tester, find.text('カスタム').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.enterText(find.widgetWithText(TextFormField, '間隔'), '2');
    await calendarTapVisible(tester, find.widgetWithText(FilterChip, '木'));
    await calendarTapVisible(tester, find.widgetWithText(FilterChip, '土'));
    await calendarTapVisible(tester, find.text('終了しない'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await calendarTapVisible(tester, find.text('回数指定').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, '回数'), '10');
    await tester.ensureVisible(find.text('決定').last);
    await calendarTapVisible(tester, find.text('決定').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('2週間ごとの木・土曜日、10回'), findsOneWidget);
    await calendarTapVisible(tester, find.text('作成'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    final saved =
        verify(harness.create.execute(captureAny)).captured.single
            as CalendarEventDto;
    expect(saved.recurrenceRule, 'FREQ=WEEKLY;INTERVAL=2;BYDAY=TH,SA;COUNT=10');
    expect(tester.takeException(), isNull);
  });
  testWidgets('地域のない予定は未設定と表示し、選んだ都市を毎日の予定に保存する', (tester) async {
    const channel = MethodChannel('memora/device_time_zone');
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async => 'Asia/Tokyo');
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final harness = CalendarTestHarness()
      ..savedEvents.add(calendarTestEvent('e', '予定'));
    await harness.pump(tester);
    await calendarTapVisible(tester, find.byKey(calendarTestDay2));
    await tester.pump();
    await calendarTapVisible(tester, find.byKey(calendarTestDay2));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await calendarTapVisible(tester, find.widgetWithText(ListTile, '予定'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await editCalendarTestEvent(tester);
    await tester.ensureVisible(find.text('繰り返さない'));
    await calendarTapVisible(tester, find.text('繰り返さない'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await calendarTapVisible(tester, find.text('毎日').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('未設定'), findsNWidgets(2));
    await calendarTapVisible(tester, find.byTooltip('開始タイムゾーンを編集'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('東京'));
    await tester.pumpAndSettle();
    await calendarTapVisible(tester, find.byTooltip('終了タイムゾーンを編集'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.ensureVisible(find.text('ロサンゼルス'));
    await tester.tap(find.text('ロサンゼルス'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('東京'), findsOneWidget);
    expect(find.text('ロサンゼルス'), findsOneWidget);
    await calendarTapVisible(tester, find.text('保存'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    final saved =
        verify(harness.update.execute(captureAny)).captured.single
            as CalendarEventDto;
    expect(saved.recurrenceRule, 'FREQ=DAILY');
    expect(saved.timeZone, 'Asia/Tokyo');
    expect(saved.endTimeZone, 'America/Los_Angeles');
  });
  testWidgets('独立した通常予定は復元操作や系列の変更範囲を表示せず通常編集する', (tester) async {
    final normal = calendarTestEvent('normal', '独立した予定');
    final harness = CalendarTestHarness()..savedEvents.add(normal);
    await harness.pump(tester);
    await calendarTapVisible(tester, find.byKey(calendarTestDay2));
    await tester.pump();
    await calendarTapVisible(tester, find.byKey(calendarTestDay2));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await calendarTapVisible(tester, find.widgetWithText(ListTile, '独立した予定'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await editCalendarTestEvent(tester);
    expect(find.text('個別変更をリセット'), findsNothing);
    await tester.enterText(find.widgetWithText(TextFormField, 'タイトル'), '通常編集');
    await calendarTapVisible(tester, find.text('保存'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('この予定とこれ以降'), findsNothing);
    final saved =
        verify(harness.update.execute(captureAny)).captured.single
            as CalendarEventDto;
    expect(saved.id, normal.id);
    expect(saved.originalStartDateTime, isNull);
    expect(saved.recurrenceRule, isNull);
    verifyZeroInteractions(harness.changeRecurrence);
  });
  for (final deleting in [false, true]) {
    testWidgets('繰り返しの変更と削除で個別に変更した予定が残ることを伝える（$deleting）', (tester) async {
      final source = calendarTestEvent('e', '系列').copyWith(
        recurrenceRule: 'FREQ=DAILY;COUNT=3',
        timeZone: 'Asia/Tokyo',
        overrides: [
          CalendarEventOverride(
            originalStartDateTime: DateTime(2026, 10, 3, 9),
            isCancelled: true,
          ),
        ],
      );
      final harness = CalendarTestHarness()..savedEvents.add(source);
      await harness.pump(tester);
      await calendarTapVisible(tester, find.byKey(calendarTestDay2));
      await tester.pump();
      await calendarTapVisible(tester, find.byKey(calendarTestDay2));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await calendarTapVisible(tester, find.widgetWithText(ListTile, '系列'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await editCalendarTestEvent(tester);
      await calendarTapVisible(tester, find.text(deleting ? '削除' : '保存'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await calendarTapVisible(tester, find.text('この予定とこれ以降'));
      await tester.pump();
      expect(find.text('以前「この予定のみ」で変更した予定は残ります。'), findsOneWidget);
      await calendarTapVisible(
        tester,
        find.widgetWithText(FilledButton, deleting ? '削除する' : '保存'),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      verify(
        harness.changeRecurrence.execute(
          any,
          source.startDateTime.toUtc(),
          CalendarChangeScope.following,
          changes: deleting ? null : anyNamed('changes'),
        ),
      ).called(1);
    });
  }
  testWidgets('繰り返し予定の日付と終日区分を編集すると変更範囲が表示される', (tester) async {
    final harness = CalendarTestHarness()
      ..savedEvents.add(
        CalendarEventDto(
          id: 'e',
          groupId: 'g1',
          labelId: 'family',
          title: '週の系列',
          startDateTime: DateTime.utc(2026, 10, 2),
          endDateTime: DateTime.utc(2026, 10, 5),
          isAllDay: true,
          recurrenceRule: 'FREQ=WEEKLY;BYDAY=FR;UNTIL=20270101',
        ),
      );
    await harness.pump(tester);
    await calendarTapVisible(tester, find.byKey(calendarTestDay2));
    await tester.pump();
    await calendarTapVisible(tester, find.byKey(calendarTestDay2));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await calendarTapVisible(tester, find.widgetWithText(ListTile, '週の系列'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await editCalendarTestEvent(tester);
    await calendarTapVisible(tester, find.text('開始日: 2026/10/2'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(CustomDatePickerDialog), findsOneWidget);
    await calendarTapVisible(tester, find.byKey(const Key('date_header')));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('date_field')), '20261003');
    await calendarTapVisible(tester, find.text('確定'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await calendarTapVisible(tester, find.text('終日'));
    await tester.pump();
    expect(find.text('開始日: 2026/10/3'), findsOneWidget);
    expect(find.byKey(const Key('calendar_start_time')), findsOneWidget);
    await calendarTapVisible(tester, find.text('保存'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('この予定のみ'), findsOneWidget);
    expect(find.text('この予定とこれ以降'), findsOneWidget);
    expect(find.text('すべての予定'), findsOneWidget);
  });
  for (final until in [false, true]) {
    testWidgets('23時59分でも選択画面の初期日と確定後の日付を維持する（$until）', (tester) async {
      final source = calendarTestEvent('e', '夜の予定').copyWith(
        startDateTime: until
            ? DateTime.utc(2026, 10, 2, 9)
            : DateTime(2026, 10, 2, 22),
        endDateTime: until
            ? DateTime.utc(2026, 10, 2, 10)
            : DateTime(2026, 10, 2, 23, 59),
        recurrenceRule: until ? 'FREQ=DAILY;UNTIL=20261005T145959Z' : null,
        timeZone: until ? 'Asia/Tokyo' : null,
      );
      final harness = CalendarTestHarness()..savedEvents.add(source);
      await harness.pump(tester);
      await calendarTapVisible(tester, find.byKey(calendarTestDay2));
      await tester.pump();
      await calendarTapVisible(tester, find.byKey(calendarTestDay2));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await calendarTapVisible(tester, find.widgetWithText(ListTile, '夜の予定'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await editCalendarTestEvent(tester);
      if (until) {
        final summary = find.text('毎日、2026/10/5まで');
        await tester.ensureVisible(summary);
        await calendarTapVisible(tester, summary);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        await calendarTapVisible(tester, find.text('カスタム').last);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
      }
      final date = until
          ? find.descendant(
              of: find.widgetWithText(AlertDialog, 'カスタムの繰り返し'),
              matching: find.textContaining('終了日:'),
            )
          : find.text('終了日: 2026/10/2');
      await tester.ensureVisible(date);
      await calendarTapVisible(tester, date);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(CustomDatePickerDialog), findsOneWidget);
      expect(
        find.text(until ? '2026年10月5日 (月)' : '2026年10月2日 (金)'),
        findsOneWidget,
      );
      await calendarTapVisible(tester, find.byKey(const Key('date_header')));
      await tester.pump();
      final input = tester.widget<TextField>(
        find.byKey(const Key('date_field')),
      );
      expect(input.controller!.text, until ? '2026/10/05' : '2026/10/02');
      await calendarTapVisible(tester, find.text('確定'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      if (until) {
        await tester.ensureVisible(find.text('決定').last);
        await calendarTapVisible(tester, find.text('決定').last);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
      }
      await calendarTapVisible(tester, find.text('保存'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      if (until) {
        await calendarTapVisible(tester, find.text('すべての予定'));
        await tester.pump();
        await calendarTapVisible(
          tester,
          find.widgetWithText(FilledButton, '保存'),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        final saved =
            verify(
                  harness.changeRecurrence.execute(
                    any,
                    any,
                    CalendarChangeScope.all,
                    changes: captureAnyNamed('changes'),
                  ),
                ).captured.single
                as CalendarEventDto;
        expect(saved.recurrenceRule, source.recurrenceRule);
      } else {
        final saved =
            verify(harness.update.execute(captureAny)).captured.single
                as CalendarEventDto;
        expect(saved.endDateTime, source.endDateTime);
      }
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('繰り返しの終了日も共通の日付直接入力で設定して保存できる', (tester) async {
    final harness = CalendarTestHarness();
    await harness.pump(tester);
    await calendarTapVisible(tester, find.byTooltip('予定を追加'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.enterText(find.widgetWithText(TextFormField, 'タイトル'), '期日付き');
    await tester.ensureVisible(find.text('繰り返さない'));
    await calendarTapVisible(tester, find.text('繰り返さない'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await calendarTapVisible(tester, find.text('カスタム').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await calendarTapVisible(tester, find.widgetWithText(FilterChip, '木'));
    await tester.ensureVisible(find.text('終了しない'));
    await calendarTapVisible(tester, find.text('終了しない'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await calendarTapVisible(tester, find.text('終了日指定').last);
    await tester.pumpAndSettle();
    final until = find.descendant(
      of: find.widgetWithText(AlertDialog, 'カスタムの繰り返し'),
      matching: find.textContaining('終了日:'),
    );
    await tester.ensureVisible(until);
    await calendarTapVisible(tester, until);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(CustomDatePickerDialog), findsOneWidget);
    await calendarTapVisible(tester, find.byKey(const Key('date_header')));
    await tester.pump();
    await tester.enterText(find.byKey(const Key('date_field')), '20261031');
    await calendarTapVisible(tester, find.text('確定'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.ensureVisible(find.text('決定').last);
    await calendarTapVisible(tester, find.text('決定').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await calendarTapVisible(tester, find.text('作成'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    final saved =
        verify(harness.create.execute(captureAny)).captured.single
            as CalendarEventDto;
    expect(saved.recurrenceRule, endsWith('UNTIL=20261031'));
    expect(tester.takeException(), isNull);
  });
  testWidgets('更新した系列で選択した回がなくなると未取消の回を照会できる', (tester) async {
    final first = DateTime.utc(2026, 10, 1);
    final source = calendarTestEvent('series', '定例').copyWith(
      isAllDay: true,
      startDateTime: first,
      endDateTime: DateTime.utc(2026, 10, 2),
      recurrenceRule: 'FREQ=DAILY',
      overrides: [CalendarEventOverride(originalStartDateTime: first)],
    );
    final harness = CalendarTestHarness()..savedEvents.add(source);
    await harness.pump(tester);
    when(
      harness.changeRecurrence.execute(
        any,
        DateTime.utc(2026, 10, 2),
        CalendarChangeScope.all,
        changes: anyNamed('changes'),
      ),
    ).thenAnswer((_) async {
      harness.savedEvents[0] = source.copyWith(recurrenceRule: 'FREQ=MONTHLY');
      return source.id;
    });
    await calendarTapVisible(tester, find.byKey(calendarTestDay2));
    await tester.pumpAndSettle();
    await calendarTapVisible(tester, find.byKey(calendarTestDay2));
    await tester.pumpAndSettle();
    await calendarTapVisible(tester, find.widgetWithText(ListTile, '定例'));
    await tester.pumpAndSettle();
    await editCalendarTestEvent(tester);
    await calendarTapVisible(tester, find.widgetWithText(ListTile, '繰り返し'));
    await tester.pumpAndSettle();
    await calendarTapVisible(tester, find.text('毎月'));
    await tester.pumpAndSettle();
    await calendarTapVisible(tester, find.text('保存'));
    await tester.pumpAndSettle();
    await calendarTapVisible(tester, find.text('すべての予定'));
    await tester.pump();
    await calendarTapVisible(tester, find.widgetWithText(FilledButton, '保存'));
    await tester.pumpAndSettle();

    expect(find.text('予定の照会'), findsOneWidget);
    expect(find.text('2026/11/1 〜 2026/11/1（終日）'), findsOneWidget);
    await editCalendarTestEvent(tester);
    expect(find.text('開始日: 2026/11/1'), findsOneWidget);
  });

  testWidgets('分割後の新しい系列を照会に表示し再編集から削除できる', (tester) async {
    final harness = CalendarTestHarness()
      ..savedEvents.add(
        calendarTestEvent('e', '定例').copyWith(
          recurrenceRule: 'FREQ=DAILY;COUNT=3',
          timeZone: 'Asia/Tokyo',
        ),
      );
    await harness.pump(tester);
    when(
      harness.changeRecurrence.execute(
        any,
        any,
        CalendarChangeScope.following,
        changes: anyNamed('changes'),
      ),
    ).thenAnswer((invocation) async {
      final changes = invocation.namedArguments[#changes] as CalendarEventDto;
      harness.savedEvents
        ..clear()
        ..add(changes.copyWith(id: 'new-series', version: 1));
      return 'new-series';
    });
    when(harness.changeRecurrence.execute(any, any, CalendarChangeScope.only))
        .thenAnswer((_) async {
          harness.savedEvents.clear();
          return null;
        });

    await calendarTapVisible(tester, find.byKey(calendarTestDay2));
    await tester.pump();
    await calendarTapVisible(tester, find.byKey(calendarTestDay2));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await calendarTapVisible(tester, find.widgetWithText(ListTile, '定例'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await editCalendarTestEvent(tester);
    await tester.enterText(find.widgetWithText(TextFormField, 'タイトル'), '変更');
    await calendarTapVisible(tester, find.text('保存'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await calendarTapVisible(tester, find.text('この予定とこれ以降'));
    await tester.pump();
    expect(find.text('以前「この予定のみ」で変更した予定は残ります。'), findsOneWidget);
    await calendarTapVisible(tester, find.widgetWithText(FilledButton, '保存'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    verify(
      harness.changeRecurrence.execute(
        any,
        any,
        CalendarChangeScope.following,
        changes: anyNamed('changes'),
      ),
    ).called(1);
    expect(find.text('予定の照会'), findsOneWidget);
    expect(find.text('変更').hitTestable(), findsOneWidget);
    await editCalendarTestEvent(tester);
    await calendarTapVisible(tester, find.text('削除'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await calendarTapVisible(tester, find.text('この予定のみ'));
    await tester.pump();
    await calendarTapVisible(tester, find.text('削除する'));
    await tester.pumpAndSettle();
    verify(
      harness.changeRecurrence.execute(
        argThat(
          isA<CalendarEventDto>().having(
            (event) => event.id,
            '予定ID',
            'new-series',
          ),
        ),
        any,
        CalendarChangeScope.only,
      ),
    ).called(1);
    expect(find.text('予定の照会'), findsNothing);
    expect(find.text('この日の予定はありません'), findsOneWidget);
    verifyZeroInteractions(harness.update);
    verifyZeroInteractions(harness.delete);
    expect(tester.takeException(), isNull);
  });
}
