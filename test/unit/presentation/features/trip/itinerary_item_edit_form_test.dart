import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:memora/application/dtos/trip/itinerary_item_dto.dart';
import 'package:memora/infrastructure/time/fixed_app_clock.dart';
import 'package:memora/presentation/features/trip/itinerary_item_edit_form.dart';

void main() {
  testWidgets('狭い画面でも選択済みの日付を省略せず表示する', (tester) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: ItineraryItemEditForm(
              item: ItineraryItemDto(
                id: 'item',
                tripId: 'trip',
                name: '朝食',
                startDateTime: DateTime(2024, 1, 2, 8),
                endDateTime: DateTime(2024, 1, 2, 9),
              ),
              groupId: 'g',
              mapViewBuilder: null,
              clock: FixedAppClock(DateTime(2026, 12, 2)),
              onClose: () {},
              onSaved: (_) async => true,
            ),
          ),
        ),
      ),
    );
    final date = tester.renderObject<RenderParagraph>(
      find.text('開始日: 2024/1/2'),
    );
    expect(date.didExceedMaxLines, isFalse);
    for (final period in ['start', 'end']) {
      final dateField = find.byKey(Key('itinerary_edit_${period}_date_field'));
      final timeField = find.byKey(Key('itinerary_edit_${period}_time_field'));
      expect(
        tester.getSize(dateField).height,
        tester.getSize(timeField).height,
      );
      expect(
        find.descendant(of: dateField, matching: find.byIcon(Icons.clear)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: timeField, matching: find.byIcon(Icons.clear)),
        findsOneWidget,
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('旅程の時刻欄の×は時刻だけを消し日付を残す', (tester) async {
    ItineraryItemDto? saved;
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: ItineraryItemEditForm(
              item: ItineraryItemDto(
                id: 'item',
                tripId: 'trip',
                name: '朝食',
                startDateTime: DateTime(2024, 1, 2, 8),
                endDateTime: DateTime(2024, 1, 2, 9),
              ),
              groupId: 'g',
              mapViewBuilder: null,
              clock: FixedAppClock(DateTime(2026, 12, 2)),
              onClose: () {},
              onSaved: (item) async {
                saved = item;
                return true;
              },
            ),
          ),
        ),
      ),
    );
    await tester.tap(
      find.byKey(const Key('itinerary_edit_start_time_clear_button')),
    );
    await tester.pump();
    expect(find.text('開始日: 2024/1/2'), findsOneWidget);
    expect(find.text('開始時刻を選択'), findsOneWidget);
    await tester.ensureVisible(find.widgetWithText(ElevatedButton, '保存'));
    await tester.tap(find.widgetWithText(ElevatedButton, '保存'));
    await tester.pump();
    expect(saved?.startDateTime, DateTime(2024, 1, 2));
    expect(saved?.endDateTime, DateTime(2024, 1, 2, 9));
  });

  testWidgets('旅程の開始・終了日時はそれぞれ日付と時刻を横並びで操作できる', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: ItineraryItemEditForm(
              item: const ItineraryItemDto(
                id: 'item',
                tripId: 'trip',
                name: '朝食',
              ),
              groupId: 'g',
              mapViewBuilder: null,
              clock: FixedAppClock(DateTime(2026, 12, 2)),
              onClose: () {},
              onSaved: (_) async => true,
            ),
          ),
        ),
      ),
    );
    for (final period in ['start', 'end']) {
      final date = find.byKey(Key('itinerary_edit_${period}_date_field'));
      final time = find.byKey(Key('itinerary_edit_${period}_time_field'));
      expect(tester.widget(date), isA<TextButton>());
      expect(tester.widget(time), isA<TextButton>());
      expect(tester.getTopLeft(date).dy, tester.getTopLeft(time).dy);
      expect(tester.getTopLeft(date).dx, lessThan(tester.getTopLeft(time).dx));
    }
    expect(find.text('開始日'), findsOneWidget);
    expect(find.text('終了日'), findsOneWidget);
    expect(find.text('開始時刻を選択'), findsOneWidget);
    expect(find.text('終了時刻を選択'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('共通入力は必須日時の不足を表示して保存を呼び出さない', (tester) async {
    var saves = 0;
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: ItineraryItemEditForm(
              item: const ItineraryItemDto(
                id: 'item',
                tripId: 'trip',
                name: '朝食',
              ),
              groupId: 'g',
              mapViewBuilder: null,
              clock: FixedAppClock(DateTime(2026, 12, 2)),
              requireDateTimes: true,
              onClose: () {},
              onSaved: (_) async {
                saves++;
                return true;
              },
            ),
          ),
        ),
      ),
    );
    await tester.ensureVisible(find.widgetWithText(ElevatedButton, '保存'));
    await tester.tap(find.widgetWithText(ElevatedButton, '保存'));
    await tester.pump();
    expect(saves, 0);
    expect(find.text('開始日時と終了日時を入力してください'), findsOneWidget);
  });

  testWidgets('保存失敗は入力を残し成功した場合だけ呼び出し元へ閉じる操作を渡す', (tester) async {
    var closed = 0;
    final first = Completer<bool>();
    var calls = 0;
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: ItineraryItemEditForm(
              item: const ItineraryItemDto(
                id: 'item',
                tripId: 'trip',
                name: '朝食',
              ),
              groupId: 'g',
              mapViewBuilder: null,
              clock: FixedAppClock(DateTime(2026, 12, 2)),
              onClose: () {
                closed++;
              },
              onSaved: (_) {
                calls++;
                return calls == 1 ? first.future : Future.value(true);
              },
            ),
          ),
        ),
      ),
    );
    final save = find.widgetWithText(ElevatedButton, '保存');
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pump();
    expect(closed, 0);
    first.complete(false);
    await tester.pump();
    expect(closed, 0);
    expect(find.text('朝食'), findsOneWidget);
    await tester.tap(save);
    await tester.pump();
    expect(closed, 1);
  });
}
