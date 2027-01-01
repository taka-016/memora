import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:memora/application/dtos/group/group_member_dto.dart';
import 'package:memora/application/dtos/trip/task_dto.dart';
import 'package:memora/application/queries/trip/task_query_service.dart';
import 'package:memora/composition_root/factories/query_service_factory.dart';
import 'package:memora/presentation/features/trip/task_view.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../../../../helpers/test_exception.dart';
import 'task_view_test.mocks.dart';

final _uuidV7Pattern = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-7[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
);

@GenerateMocks([TaskQueryService])
MockTaskQueryService _mockTaskQueryService(List<TaskDto> tasks) {
  final queryService = MockTaskQueryService();
  when(queryService.getTasksByTripId(any, orderBy: anyNamed('orderBy')))
      .thenAnswer((_) async => tasks);
  return queryService;
}

MockTaskQueryService _failingTaskQueryService() {
  final queryService = MockTaskQueryService();
  when(queryService.getTasksByTripId(any, orderBy: anyNamed('orderBy')))
      .thenThrow(TestException('通信エラー'));
  return queryService;
}

Widget _wrapWithApp(Widget child, {List<Override> overrides = const []}) {
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(
      home: Scaffold(body: SizedBox(height: 600, child: child)),
    ),
  );
}

void main() {
  group('TaskView', () {
    final members = [
      GroupMemberDto(
        memberId: 'member-1',
        groupId: 'group-1',
        displayName: '山田太郎',
      ),
    ];

    testWidgets('タスクが表示されること', (tester) async {
      final tasks = [
        TaskDto(
          id: 'task-1',
          tripId: 'trip-1',
          orderIndex: 0,
          name: 'ホテル予約',
          isCompleted: false,
        ),
      ];

      await tester.pumpWidget(
        _wrapWithApp(
          TaskView(
            tripId: 'trip-1',
            tasks: tasks,
            groupMembers: members,
            onChanged: (_) {},
          ),
        ),
      );

      expect(find.text('ホテル予約'), findsOneWidget);
    });

    testWidgets('タスク追加でリストとコールバックが更新されること', (tester) async {
      List<TaskDto> lastChanged = [];

      await tester.pumpWidget(
        _wrapWithApp(
          TaskView(
            tripId: 'trip-1',
            tasks: const [],
            groupMembers: members,
            onChanged: (updated) {
              lastChanged = updated;
            },
          ),
        ),
      );

      await tester.enterText(find.byKey(const Key('task_name_field')), '航空券手配');
      await tester.tap(find.text('作成'));
      await tester.pumpAndSettle();

      expect(find.text('航空券手配'), findsOneWidget);
      expect(lastChanged.length, 1);
      expect(lastChanged.first.name, '航空券手配');
      expect(_uuidV7Pattern.hasMatch(lastChanged.first.id), isTrue);
    });

    testWidgets('子タスクがない親タスクを開いて子タスクを追加できる', (tester) async {
      List<TaskDto> updated = [];
      final saving = Completer<void>();
      await tester.pumpWidget(
        _wrapWithApp(
          TaskView(
            tripId: 'trip-1',
            tasks: [
              TaskDto(
                id: 'parent',
                tripId: 'trip-1',
                orderIndex: 0,
                name: '準備',
                isCompleted: false,
              ),
            ],
            groupMembers: members,
            onChanged: (tasks) {
              updated = tasks;
              return saving.future;
            },
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.expand_more));
      await tester.pump();
      final card = find.byKey(const Key('parent_item_parent'));
      final childInput = find.descendant(
        of: card,
        matching: find.byType(TextField),
      );
      await tester.enterText(childInput, 'ホテル予約');
      await tester.tap(find.descendant(of: card, matching: find.text('作成')));
      await tester.pump();
      expect(tester.widget<TextField>(childInput).readOnly, isTrue);
      saving.complete();
      await tester.pumpAndSettle();

      expect(updated.last.parentTaskId, 'parent');
      expect(find.text('ホテル予約'), findsOneWidget);
    });

    testWidgets('完了済みの親タスクに子タスクを追加すると親も未完了に戻る', (tester) async {
      final changes = <List<TaskDto>>[];
      await tester.pumpWidget(
        _wrapWithApp(
          TaskView(
            tripId: 'trip-1',
            tasks: [
              TaskDto(
                id: 'parent',
                tripId: 'trip-1',
                orderIndex: 0,
                name: '準備',
                isCompleted: true,
              ),
            ],
            groupMembers: members,
            onChanged: changes.add,
          ),
        ),
      );

      await tester.tap(find.byTooltip('子タスクを開く'));
      await tester.pump();
      final card = find.byKey(const Key('parent_item_parent'));
      await tester.enterText(find.widgetWithText(TextField, '子タスク名'), 'ホテル予約');
      await tester.tap(find.descendant(of: card, matching: find.text('作成')));
      await tester.pumpAndSettle();

      final saved = changes.single;
      expect(saved.first.isCompleted, isFalse);
      expect(saved.last.parentTaskId, 'parent');
      expect(saved.last.isCompleted, isFalse);
    });

    testWidgets('チェックボックスで完了状態が更新されること', (tester) async {
      List<TaskDto> lastChanged = [];
      final tasks = [
        TaskDto(
          id: 'task-1',
          tripId: 'trip-1',
          orderIndex: 0,
          name: '観光計画',
          isCompleted: false,
        ),
      ];

      await tester.pumpWidget(
        _wrapWithApp(
          TaskView(
            tripId: 'trip-1',
            tasks: tasks,
            groupMembers: members,
            onChanged: (updated) {
              lastChanged = updated;
            },
          ),
        ),
      );

      final checkbox = find.byType(Checkbox);
      await tester.tap(checkbox);
      await tester.pumpAndSettle();

      expect(lastChanged.first.isCompleted, isTrue);
    });

    testWidgets('親タスクを完了にすると複数の子タスク（一部完了済み）が全て完了になること', (tester) async {
      List<TaskDto> lastChanged = [];
      final tasks = [
        TaskDto(
          id: 'parent-1',
          tripId: 'trip-1',
          orderIndex: 0,
          name: '準備',
          isCompleted: false,
        ),
        TaskDto(
          id: 'child-1',
          tripId: 'trip-1',
          orderIndex: 0,
          name: 'チケット手配',
          isCompleted: true,
          parentTaskId: 'parent-1',
        ),
        TaskDto(
          id: 'child-2',
          tripId: 'trip-1',
          orderIndex: 1,
          name: 'ホテル予約',
          isCompleted: false,
          parentTaskId: 'parent-1',
        ),
        TaskDto(
          id: 'child-3',
          tripId: 'trip-1',
          orderIndex: 2,
          name: '交通手段確保',
          isCompleted: false,
          parentTaskId: 'parent-1',
        ),
      ];

      await tester.pumpWidget(
        _wrapWithApp(
          TaskView(
            tripId: 'trip-1',
            tasks: tasks,
            groupMembers: members,
            onChanged: (updated) {
              lastChanged = updated;
            },
          ),
        ),
      );

      await tester.tap(find.byType(Checkbox).first);
      await tester.pumpAndSettle();

      final parent = lastChanged.firstWhere((task) => task.id == 'parent-1');
      final child1 = lastChanged.firstWhere((task) => task.id == 'child-1');
      final child2 = lastChanged.firstWhere((task) => task.id == 'child-2');
      final child3 = lastChanged.firstWhere((task) => task.id == 'child-3');

      expect(parent.isCompleted, isTrue);
      expect(child1.isCompleted, isTrue);
      expect(child2.isCompleted, isTrue);
      expect(child3.isCompleted, isTrue);
    });

    testWidgets('親タスクを完了解除しても子タスクの状態は変わらないこと', (tester) async {
      List<TaskDto> lastChanged = [];
      final tasks = [
        TaskDto(
          id: 'parent-1',
          tripId: 'trip-1',
          orderIndex: 0,
          name: '準備',
          isCompleted: true,
        ),
        TaskDto(
          id: 'child-1',
          tripId: 'trip-1',
          orderIndex: 0,
          name: 'チケット手配',
          isCompleted: true,
          parentTaskId: 'parent-1',
        ),
        TaskDto(
          id: 'child-2',
          tripId: 'trip-1',
          orderIndex: 1,
          name: 'ホテル予約',
          isCompleted: true,
          parentTaskId: 'parent-1',
        ),
      ];

      await tester.pumpWidget(
        _wrapWithApp(
          TaskView(
            tripId: 'trip-1',
            tasks: tasks,
            groupMembers: members,
            onChanged: (updated) {
              lastChanged = updated;
            },
          ),
        ),
      );

      await tester.tap(find.byType(Checkbox).first);
      await tester.pumpAndSettle();

      final parent = lastChanged.firstWhere((task) => task.id == 'parent-1');
      final child1 = lastChanged.firstWhere((task) => task.id == 'child-1');
      final child2 = lastChanged.firstWhere((task) => task.id == 'child-2');

      expect(parent.isCompleted, isFalse);
      expect(child1.isCompleted, isTrue);
      expect(child2.isCompleted, isTrue);
    });

    testWidgets('子タスクを完了にしても親タスクの状態は変わらないこと', (tester) async {
      List<TaskDto> lastChanged = [];
      final tasks = [
        TaskDto(
          id: 'parent-1',
          tripId: 'trip-1',
          orderIndex: 0,
          name: '準備',
          isCompleted: false,
        ),
        TaskDto(
          id: 'child-1',
          tripId: 'trip-1',
          orderIndex: 0,
          name: 'チケット手配',
          isCompleted: false,
          parentTaskId: 'parent-1',
        ),
      ];

      await tester.pumpWidget(
        _wrapWithApp(
          TaskView(
            tripId: 'trip-1',
            tasks: tasks,
            groupMembers: members,
            onChanged: (updated) {
              lastChanged = updated;
            },
          ),
        ),
      );

      await tester.tap(find.byType(Checkbox).at(1));
      await tester.pumpAndSettle();

      final parent = lastChanged.firstWhere((task) => task.id == 'parent-1');
      final child = lastChanged.firstWhere((task) => task.id == 'child-1');

      expect(parent.isCompleted, isFalse);
      expect(child.isCompleted, isTrue);
    });

    testWidgets('タスクタップで編集ボトムシートが開くこと', (tester) async {
      final tasks = [
        TaskDto(
          id: 'task-1',
          tripId: 'trip-1',
          orderIndex: 0,
          name: 'ホテル予約',
          isCompleted: false,
        ),
      ];

      await tester.pumpWidget(
        _wrapWithApp(
          TaskView(
            tripId: 'trip-1',
            tasks: tasks,
            groupMembers: members,
            onChanged: (_) {},
          ),
        ),
      );

      await tester.tap(find.text('ホテル予約'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('task_edit_bottom_sheet')), findsOneWidget);
    });

    testWidgets('親タスクのドラッグで並び替えた順番がコールバックされること', (tester) async {
      List<TaskDto> lastChanged = [];
      final tasks = [
        TaskDto(
          id: 'task-1',
          tripId: 'trip-1',
          orderIndex: 0,
          name: 'ホテル予約',
          isCompleted: false,
        ),
        TaskDto(
          id: 'task-2',
          tripId: 'trip-1',
          orderIndex: 1,
          name: '観光計画',
          isCompleted: false,
        ),
      ];

      await tester.pumpWidget(
        _wrapWithApp(
          TaskView(
            tripId: 'trip-1',
            tasks: tasks,
            groupMembers: members,
            onChanged: (updated) {
              lastChanged = updated;
            },
          ),
        ),
      );

      final dragHandle = find.byKey(const Key('parent_drag_task-2'));
      await tester.drag(dragHandle, const Offset(0, -200));
      await tester.pumpAndSettle();

      expect(lastChanged.first.id, 'task-2');
      expect(lastChanged.first.orderIndex, 0);
      expect(lastChanged.last.id, 'task-1');
      expect(lastChanged.last.orderIndex, 1);
    });

    testWidgets('子タスクは親タスク内でのみ並び替えられ、orderIndexが親タスク単位で採番されること', (
      tester,
    ) async {
      late List<TaskDto> lastChanged;
      final tasks = [
        TaskDto(
          id: 'parent-1',
          tripId: 'trip-1',
          orderIndex: 0,
          name: '準備',
          isCompleted: false,
        ),
        TaskDto(
          id: 'child-1',
          tripId: 'trip-1',
          orderIndex: 0,
          name: 'チケット手配',
          isCompleted: false,
          parentTaskId: 'parent-1',
        ),
        TaskDto(
          id: 'child-2',
          tripId: 'trip-1',
          orderIndex: 1,
          name: '荷造り',
          isCompleted: false,
          parentTaskId: 'parent-1',
        ),
        TaskDto(
          id: 'parent-2',
          tripId: 'trip-1',
          orderIndex: 1,
          name: '当日の流れ',
          isCompleted: false,
        ),
        TaskDto(
          id: 'child-3',
          tripId: 'trip-1',
          orderIndex: 0,
          name: '移動手段確認',
          isCompleted: false,
          parentTaskId: 'parent-2',
        ),
      ];
      lastChanged = List<TaskDto>.from(tasks);

      await tester.pumpWidget(
        _wrapWithApp(
          TaskView(
            tripId: 'trip-1',
            tasks: tasks,
            groupMembers: members,
            onChanged: (updated) {
              lastChanged = updated;
            },
          ),
        ),
      );

      final dragHandle = find.byKey(const Key('child_drag_child-2'));
      await tester.drag(dragHandle, const Offset(0, -300));
      await tester.pumpAndSettle();

      final updatedParent1Children = lastChanged
          .where((task) => task.parentTaskId == 'parent-1')
          .toList();
      final child3 = lastChanged.firstWhere((task) => task.id == 'child-3');

      expect(updatedParent1Children.first.id, 'child-2');
      expect(updatedParent1Children.first.orderIndex, 0);
      expect(updatedParent1Children[1].id, 'child-1');
      expect(updatedParent1Children[1].orderIndex, 1);
      expect(child3.orderIndex, 0);
    });

    testWidgets('親子タスクの折り畳みが動作すること', (tester) async {
      final tasks = [
        TaskDto(
          id: 'parent',
          tripId: 'trip-1',
          orderIndex: 0,
          name: '準備',
          isCompleted: false,
        ),
        TaskDto(
          id: 'child',
          tripId: 'trip-1',
          orderIndex: 1,
          name: 'チケット手配',
          isCompleted: false,
          parentTaskId: 'parent',
        ),
      ];

      await tester.pumpWidget(
        _wrapWithApp(
          TaskView(
            tripId: 'trip-1',
            tasks: tasks,
            groupMembers: members,
            onChanged: (_) {},
          ),
        ),
      );

      expect(find.text('チケット手配'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.expand_less));
      await tester.pumpAndSettle();
      expect(find.text('チケット手配'), findsNothing);
      await tester.tap(find.byIcon(Icons.expand_more));
      await tester.pumpAndSettle();
      expect(find.text('チケット手配'), findsOneWidget);
    });

    testWidgets('子タスク削除後に親タスクを削除できること', (tester) async {
      List<TaskDto> lastChanged = [];
      final tasks = [
        TaskDto(
          id: 'parent',
          tripId: 'trip-1',
          orderIndex: 0,
          name: '準備',
          isCompleted: false,
        ),
        TaskDto(
          id: 'child',
          tripId: 'trip-1',
          orderIndex: 1,
          name: 'チケット手配',
          isCompleted: false,
          parentTaskId: 'parent',
        ),
      ];

      await tester.pumpWidget(
        _wrapWithApp(
          TaskView(
            tripId: 'trip-1',
            tasks: tasks,
            groupMembers: members,
            onChanged: (updated) {
              lastChanged = updated;
            },
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('delete_task_child')).first);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('delete_task_parent')).first);
      await tester.pumpAndSettle();

      expect(find.text('チケット手配'), findsNothing);
      expect(find.text('準備'), findsNothing);
      expect(lastChanged, isEmpty);
    });

    testWidgets('子タスクを持つ親タスクには削除ボタンが表示されないこと', (tester) async {
      final tasks = [
        TaskDto(
          id: 'parent',
          tripId: 'trip-1',
          orderIndex: 0,
          name: '準備',
          isCompleted: false,
        ),
        TaskDto(
          id: 'child',
          tripId: 'trip-1',
          orderIndex: 0,
          name: 'チケット手配',
          isCompleted: false,
          parentTaskId: 'parent',
        ),
      ];

      await tester.pumpWidget(
        _wrapWithApp(
          TaskView(
            tripId: 'trip-1',
            tasks: tasks,
            groupMembers: members,
            onChanged: (_) {},
          ),
        ),
      );

      expect(find.byKey(const Key('delete_task_parent')), findsNothing);
    });

    testWidgets('通常メンバー一覧にいない担当は元IDも表示せずタスクだけ表示すること', (tester) async {
      final tasks = [
        TaskDto(
          id: 'task-1',
          tripId: 'trip-1',
          orderIndex: 0,
          name: 'ホテル予約',
          isCompleted: false,
          assignedMemberId: 'unknown-member',
        ),
      ];

      await tester.pumpWidget(
        _wrapWithApp(
          TaskView(
            tripId: 'trip-1',
            tasks: tasks,
            groupMembers: members,
            onChanged: (_) {},
          ),
        ),
      );

      expect(find.text('担当: unknown-member'), findsNothing);
      expect(find.text('ホテル予約'), findsOneWidget);
    });

    testWidgets('孤立した子タスクが親タスクとして表示されること', (tester) async {
      List<TaskDto> lastChanged = [];
      final tasks = [
        TaskDto(
          id: 'task-1',
          tripId: 'trip-1',
          orderIndex: 0,
          name: '親タスク',
          isCompleted: false,
        ),
        TaskDto(
          id: 'task-2',
          tripId: 'trip-1',
          orderIndex: 0,
          name: '孤立した子タスク',
          isCompleted: false,
          parentTaskId: 'non-existent-parent',
        ),
      ];

      await tester.pumpWidget(
        _wrapWithApp(
          TaskView(
            tripId: 'trip-1',
            tasks: tasks,
            groupMembers: members,
            onChanged: (changed) {
              lastChanged = changed;
            },
          ),
        ),
      );

      // 孤立した子タスクが親タスクとして表示される
      expect(find.text('孤立した子タスク'), findsOneWidget);

      // チェックボックスをタップしてonChangedをトリガー
      final checkboxes = find.byType(Checkbox);
      await tester.tap(checkboxes.first);
      await tester.pumpAndSettle();

      // onChangedで渡されるリストでは、孤立した子タスクのparentTaskIdがnullになっている
      expect(lastChanged.length, 2);
      final orphanTask = lastChanged.firstWhere((t) => t.id == 'task-2');
      expect(orphanTask.parentTaskId, isNull);
      expect(orphanTask.name, '孤立した子タスク');
    });

    testWidgets('新規旅行ではコピーアイコンが使用不可であること', (tester) async {
      await tester.pumpWidget(
        _wrapWithApp(
          TaskView(
            tripId: null,
            tasks: const [],
            groupMembers: members,
            onChanged: (_) {},
          ),
        ),
      );

      final copyButton = tester.widget<IconButton>(
        find.byKey(const Key('task_copy_button')),
      );

      expect(copyButton.onPressed, isNull);
    });

    testWidgets('コピー元の旅行画面を閉じて別の旅行へペーストするとタスクが置き換わること', (tester) async {
      List<TaskDto> lastChanged = [];
      final tasks = [
        TaskDto(
          id: 'task-1',
          tripId: 'trip-1',
          orderIndex: 0,
          name: '元のタスク',
          isCompleted: false,
        ),
      ];
      final copiedTasks = [
        TaskDto(
          id: 'copied-task',
          tripId: 'trip-1',
          orderIndex: 0,
          name: 'コピー済みタスク',
          isCompleted: false,
        ),
      ];
      final mockQueryService = _mockTaskQueryService(copiedTasks);

      await tester.pumpWidget(
        _wrapWithApp(
          Builder(
            builder: (context) {
              return Column(
                children: [
                  for (final tripId in ['trip-1', 'trip-2'])
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).push<void>(
                          MaterialPageRoute(
                            builder: (_) => Scaffold(
                              appBar: AppBar(title: Text(tripId)),
                              body: TaskView(
                                tripId: tripId,
                                tasks: tasks,
                                groupMembers: members,
                                onChanged: (updated) {
                                  lastChanged = updated;
                                },
                              ),
                            ),
                          ),
                        );
                      },
                      child: Text(tripId),
                    ),
                ],
              );
            },
          ),
          overrides: [
            taskQueryServiceProvider.overrideWithValue(mockQueryService),
          ],
        ),
      );

      await tester.tap(find.text('trip-1'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('task_copy_button')));
      await tester.pump();

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(TaskView), findsNothing);

      await tester.tap(find.text('trip-2'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('task_paste_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('task_paste_confirm_button')));
      await tester.pumpAndSettle();

      expect(find.text('元のタスク'), findsNothing);
      expect(find.text('コピー済みタスク'), findsOneWidget);
      expect(lastChanged.length, 1);
      expect(lastChanged.first.name, 'コピー済みタスク');
      expect(lastChanged.first.tripId, 'trip-2');
      verify(
        mockQueryService.getTasksByTripId(
          'trip-1',
          orderBy: anyNamed('orderBy'),
        ),
      ).called(1);
    });

    testWidgets('ペースト確認ダイアログのキャンセルでタスクが変更されないこと', (tester) async {
      List<TaskDto> lastChanged = [];
      final tasks = [
        TaskDto(
          id: 'task-1',
          tripId: 'trip-1',
          orderIndex: 0,
          name: '元のタスク',
          isCompleted: false,
        ),
      ];
      final copiedTasks = [
        TaskDto(
          id: 'copied-task',
          tripId: 'trip-1',
          orderIndex: 0,
          name: 'コピー済みタスク',
          isCompleted: false,
        ),
      ];
      final mockQueryService = _mockTaskQueryService(copiedTasks);

      await tester.pumpWidget(
        _wrapWithApp(
          TaskView(
            tripId: 'trip-1',
            tasks: tasks,
            groupMembers: members,
            onChanged: (updated) {
              lastChanged = updated;
            },
          ),
          overrides: [
            taskQueryServiceProvider.overrideWithValue(mockQueryService),
          ],
        ),
      );

      await tester.tap(find.byKey(const Key('task_copy_button')));
      await tester.pump();

      await tester.tap(find.byKey(const Key('task_paste_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('キャンセル'));
      await tester.pumpAndSettle();

      expect(find.text('元のタスク'), findsOneWidget);
      expect(find.text('コピー済みタスク'), findsNothing);
      expect(lastChanged, isEmpty);
    });

    testWidgets('ペースト元の取得中はタスクを追加できない', (tester) async {
      final copied = Completer<List<TaskDto>>();
      final query = MockTaskQueryService();
      when(query.getTasksByTripId(any, orderBy: anyNamed('orderBy')))
          .thenAnswer((_) => copied.future);
      final changes = <List<TaskDto>>[];

      await tester.pumpWidget(
        _wrapWithApp(
          TaskView(
            tripId: 'trip-1',
            tasks: const [],
            groupMembers: members,
            onChanged: changes.add,
          ),
          overrides: [taskQueryServiceProvider.overrideWithValue(query)],
        ),
      );
      await tester.enterText(
        find.byKey(const Key('task_name_field')),
        '追加のタスク',
      );
      await tester.tap(find.byKey(const Key('task_copy_button')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('task_paste_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('task_paste_confirm_button')));
      await tester.pumpAndSettle();

      await tester.tap(find.text('作成'));
      await tester.pump();
      expect(changes, isEmpty);

      copied.complete([
        TaskDto(
          id: 'copied',
          tripId: 'trip-1',
          orderIndex: 0,
          name: 'コピー済みタスク',
          isCompleted: false,
        ),
      ]);
      await tester.pumpAndSettle();
      expect(changes.single.single.name, 'コピー済みタスク');
    });

    testWidgets('ペースト時に失敗するとエラーメッセージが表示されること', (tester) async {
      final tasks = [
        TaskDto(
          id: 'task-1',
          tripId: 'trip-1',
          orderIndex: 0,
          name: '元のタスク',
          isCompleted: false,
        ),
      ];

      await tester.pumpWidget(
        _wrapWithApp(
          TaskView(
            tripId: 'trip-1',
            tasks: tasks,
            groupMembers: members,
            onChanged: (_) {},
          ),
          overrides: [
            taskQueryServiceProvider.overrideWithValue(
              _failingTaskQueryService(),
            ),
          ],
        ),
      );

      await tester.tap(find.byKey(const Key('task_copy_button')));
      await tester.pump();

      await tester.tap(find.byKey(const Key('task_paste_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('task_paste_confirm_button')));
      await tester.pumpAndSettle();

      expect(find.textContaining('タスクの取得に失敗しました'), findsOneWidget);
    });

    testWidgets('ペースト時にIDと親子関係が再生成されること', (tester) async {
      List<TaskDto> lastChanged = [];
      final copiedTasks = [
        TaskDto(
          id: 'parent-1',
          tripId: 'trip-1',
          orderIndex: 0,
          name: '親タスク',
          isCompleted: false,
        ),
        TaskDto(
          id: 'child-1',
          tripId: 'trip-1',
          orderIndex: 0,
          name: '子タスク',
          isCompleted: false,
          parentTaskId: 'parent-1',
        ),
      ];
      final mockQueryService = _mockTaskQueryService(copiedTasks);

      await tester.pumpWidget(
        _wrapWithApp(
          TaskView(
            tripId: 'trip-2',
            tasks: const [],
            groupMembers: members,
            onChanged: (updated) {
              lastChanged = updated;
            },
          ),
          overrides: [
            taskQueryServiceProvider.overrideWithValue(mockQueryService),
          ],
        ),
      );

      await tester.tap(find.byKey(const Key('task_copy_button')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('task_paste_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('task_paste_confirm_button')));
      await tester.pumpAndSettle();

      final parent = lastChanged.firstWhere((task) => task.name == '親タスク');
      final child = lastChanged.firstWhere((task) => task.name == '子タスク');

      expect(parent.id, isNot('parent-1'));
      expect(child.id, isNot('child-1'));
      expect(_uuidV7Pattern.hasMatch(parent.id), isTrue);
      expect(_uuidV7Pattern.hasMatch(child.id), isTrue);
      expect(parent.tripId, 'trip-2');
      expect(child.tripId, 'trip-2');
      expect(child.parentTaskId, parent.id);
    });
  });
}
