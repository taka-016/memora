part of 'top_page_test_support.dart';

extension TopPageAndroidWidgetTests on TopPageTestContext {
  void registerAndroidWidgetTests() {
    testWidgets('ウィジェット起動URIの確認中はグループ選択を表示しない', (WidgetTester tester) async {
      await tester.pumpWidget(
        createTestWidget(
          currentMember: testMember,
          androidWidgetLaunchNotifier:
              _InitialUriLoadingAndroidWidgetLaunchNotifier(),
        ),
      );
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byKey(const Key('group_list')), findsNothing);
      expect(find.text('グループを選択'), findsNothing);
    });

    testWidgets('通常起動では旅行管理から戻った後も年表のスクロール位置を維持する', (
      WidgetTester tester,
    ) async {
      final singleGroup = [groupsWithMembers.first];
      await tester.pumpWidget(
        createTestWidget(availableGroupsWithMembers: singleGroup),
      );
      await tester.pumpAndSettle();

      final horizontalScrollView = findTimelineHorizontalScrollView();
      final scrollController = tester
          .widget<SingleChildScrollView>(horizontalScrollView)
          .controller!;
      scrollController.jumpTo(0);

      unawaited(
        TripManagementRoute(
          groupId: singleGroup.single.id,
          year: fixedNow.year - 1,
        ).push<void>(tester.element(find.byKey(const Key('group_timeline')))),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('back_button')));
      await tester.pumpAndSettle();

      expect(scrollController.offset, 0);
    });

    testWidgets('ウィジェットの設定画面起動要求で設定画面を開く', (WidgetTester tester) async {
      await tester.pumpWidget(
        createTestWidget(
          currentMember: testMember,
          androidWidgetLaunchNotifier: _ResolvedAndroidWidgetLaunchNotifier(
            const AndroidWidgetSettingsLaunchDestination(memberId: 'admin1'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('settings')), findsOneWidget);
      expect(find.byKey(const Key('group_list')), findsNothing);
    });
  }
}
