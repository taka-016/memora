import 'package:memora/application/dtos/calendar/calendar_label_dto.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:memora/application/dtos/calendar/calendar_event_dto.dart';
import 'package:memora/presentation/features/calendar/calendar_event_input_page.dart';

import 'calendar_test_support.dart';
import 'calendar_event_details_test.dart' show field, openEvent;
import '../../notifiers/calendar/calendar_mutation_coordinator_test.mocks.dart';
import '../../../../helpers/test_exception.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  testWidgets('非表示グループへの新規予定は確認ダイアログの作成で確定する', (tester) async {
    final harness = CalendarTestHarness();
    await harness.pump(tester);
    await calendarTapVisible(tester, find.byTooltip('予定を追加'));
    await tester.pumpAndSettle();
    await tester.enterText(field('タイトル'), '友人との予定');
    await tester.tap(find.widgetWithText(DropdownMenu<String>, '保存先グループ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('友人').last);
    await tester.pumpAndSettle();

    await calendarTapVisible(tester, find.widgetWithText(ElevatedButton, '作成'));
    await tester.pumpAndSettle();

    expect(find.text('保存先の確認'), findsOneWidget);
    expect(harness.savedEvents, isEmpty);
    await tester.tap(find.widgetWithText(FilledButton, '作成'));
    await tester.pumpAndSettle();
    expect(harness.savedEvents.single.groupId, 'g2');
  });

  testWidgets('展開回からの移動は系列全体だけを確認し日時・ラベルを固定する', (tester) async {
    tester.view.physicalSize = const Size(1000, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final move = MockMoveCalendarEventUsecase();
    final source = calendarTestEvent(
      'series',
      '予定',
    ).copyWith(recurrenceRule: 'FREQ=DAILY;COUNT=5', timeZone: 'Asia/Tokyo');
    final harness = CalendarTestHarness()..savedEvents.add(source);
    await harness.pump(tester, move: move);
    await openEvent(tester);
    await editCalendarTestEvent(tester);
    await tester.tap(find.widgetWithText(DropdownMenu<String>, '保存先グループ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('友人').last);
    await tester.pumpAndSettle();
    final recurrenceTile = tester.widget<ListTile>(
      find.widgetWithText(ListTile, '繰り返し'),
    );
    expect(recurrenceTile.onTap, isNull);
    expect(
      tester
          .widget<TextButton>(find.widgetWithText(TextButton, '開始日: 2026/10/2'))
          .onPressed,
      isNull,
    );
    await tester.ensureVisible(find.text('保存'));
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    expect(find.textContaining('系列全体を移動'), findsOneWidget);
    expect(find.text('この予定のみ'), findsNothing);
    await tester.tap(find.widgetWithText(FilledButton, '保存'));
    await tester.pumpAndSettle();
    final arguments = verify(move.execute(captureAny, captureAny, any)).captured
        .cast<CalendarEventDto>();
    expect(arguments.first.originalStartDateTime, isNull);
    expect(arguments.first.startDateTime, source.startDateTime);
    expect(arguments.last.groupId, 'g2');
  });
  testWidgets('非表示グループへの移動は失敗時に入力を保持し成功後は照会に色ラベルを表示する', (tester) async {
    tester.view.physicalSize = const Size(1000, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final move = MockMoveCalendarEventUsecase();
    final harness = CalendarTestHarness()
      ..savedEvents.add(calendarTestEvent('event', '予定'));
    await harness.pump(tester, move: move);
    const label = CalendarLabelDto(
      id: 'friend-label',
      groupId: 'g2',
      name: '友人の任意ラベル',
      color: '#123ABC',
    );
    when(harness.labels.execute('g2')).thenAnswer((_) async => [label]);

    await openEvent(tester);
    await editCalendarTestEvent(tester);
    await tester.enterText(field('タイトル'), '入力中');
    await tester.tap(find.widgetWithText(DropdownMenu<String>, '保存先グループ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('友人').last);
    await tester.pumpAndSettle();
    await tester.tap(calendarLabelDropdown());
    await tester.pumpAndSettle();
    await tester.tap(find.text(label.name).last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('保存'));
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    expect(find.text('保存先の確認'), findsOneWidget);
    expect(find.textContaining('表示から外れます'), findsOneWidget);
    await tester.tap(find.text('キャンセル').last);
    await tester.pumpAndSettle();
    verifyNever(move.execute(any, any, any));
    expect(tester.widget<TextField>(field('タイトル')).controller!.text, '入力中');
    when(move.execute(any, any, any)).thenThrow(TestException('保存失敗'));
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, '保存'));
    await tester.pumpAndSettle();
    expect(find.byType(CalendarEventInputPage), findsOneWidget);
    expect(tester.widget<TextField>(field('タイトル')).controller!.text, '入力中');
    when(move.execute(any, any, any)).thenAnswer((invocation) async {
      harness.savedEvents[0] =
          invocation.positionalArguments[1] as CalendarEventDto;
    });
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, '保存'));
    await tester.pumpAndSettle();
    final input =
        verify(move.execute(any, captureAny, any)).captured.last
            as CalendarEventDto;
    expect(input.groupId, 'g2');
    expect(input.labelId, label.id);
    expect(input.title, '入力中');
    expect(find.text('予定の照会'), findsOneWidget);
    expect(find.text('保存先: 友人'), findsOneWidget);
    expect(find.text('色ラベル: ${label.name}'), findsOneWidget);
  });
}
