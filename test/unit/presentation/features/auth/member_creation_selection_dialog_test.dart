import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:memora/presentation/features/auth/member_creation_selection_dialog.dart';

void main() {
  testWidgets('初回ログインのメンバー作成は作成ボタンで確定する', (tester) async {
    MemberCreationOption? selection;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                selection = await MemberCreationSelectionDialog.show(context);
              },
              child: const Text('開く'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('開く'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, '作成'));
    await tester.pumpAndSettle();

    expect(selection, MemberCreationOption.createNew);
  });
}
