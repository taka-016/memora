import 'package:memora/application/usecases/member/membership_operation.dart';
import 'package:memora/composition_root/providers/member_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:memora/application/dtos/group/group_dto.dart';
import 'package:memora/application/dtos/member/member_dto.dart';
import 'package:memora/presentation/features/group/group_edit_modal.dart';
import 'package:memora/presentation/notifiers/member/current_member_notifier.dart';
import 'package:memora/presentation/notifiers/group/group_management_notifier.dart';
import 'package:memora/presentation/shared/dialogs/delete_confirm_dialog.dart';

class GroupManagement extends HookConsumerWidget {
  const GroupManagement({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentMember = ref.watch(currentMemberNotifierProvider).member;
    if (currentMember == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final managementProvider = groupManagementNotifierProvider(currentMember);
    final managementState = ref.watch(managementProvider);
    final managementNotifier = ref.read(managementProvider.notifier);
    final isGroupOperationInProgressRef = useRef(false);

    void showSnackBar(String message) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }

    ref.listen<AsyncValue<GroupManagementState>>(managementProvider, (
      previous,
      next,
    ) {
      final loadFailed =
          next.hasError &&
          (!(previous?.hasError ?? false) || previous?.error != next.error);
      if (loadFailed) {
        showSnackBar('データの読み込みに失敗しました: ${next.error}');
        return;
      }
    });

    Future<T> runExclusiveGroupOperation<T>({
      required T blockedResult,
      required Future<T> Function() execute,
    }) async {
      if (isGroupOperationInProgressRef.value) {
        return blockedResult;
      }
      isGroupOperationInProgressRef.value = true;
      try {
        return await execute();
      } finally {
        isGroupOperationInProgressRef.value = false;
      }
    }

    Future<bool> runMutationWithFeedback({
      required Future<bool> Function() execute,
      required String successMessage,
      required String failureMessage,
    }) {
      return runExclusiveGroupOperation(
        blockedResult: false,
        execute: () async {
          try {
            final succeeded = await execute();
            if (!context.mounted || !succeeded) {
              return false;
            }
            showSnackBar(successMessage);
            return true;
          } on MembershipDeferred catch (e) {
            if (context.mounted) showSnackBar(e.toString());
            return false;
          } catch (e) {
            if (context.mounted) {
              showSnackBar('$failureMessage: $e');
            }
            return false;
          }
        },
      );
    }

    Future<List<MemberDto>?> getAvailableMembersForEdit() {
      return runExclusiveGroupOperation(
        blockedResult: null,
        execute: () async {
          try {
            return await ref
                .read(getManagedMembersUsecaseProvider)
                .execute(currentMember);
          } catch (e) {
            if (context.mounted) {
              showSnackBar('メンバー情報の取得に失敗しました: $e');
            }
            return null;
          }
        },
      );
    }

    Future<void> refreshGroups() async {
      await runExclusiveGroupOperation(
        blockedResult: false,
        execute: () async {
          try {
            final refreshStarted = await managementNotifier.refreshGroups();
            if (!refreshStarted) {
              return false;
            }
            await ref.read(managementProvider.future);
          } catch (_) {
            // 失敗表示はProviderのAsyncErrorを監視するref.listenで行う。
          }
          return true;
        },
      );
    }

    Future<void> showDeleteConfirmDialog(GroupDto groupWithMembers) async {
      if (isGroupOperationInProgressRef.value) {
        return;
      }
      await DeleteConfirmDialog.show(
        context,
        title: 'グループ削除',
        content: '${groupWithMembers.name}を削除しますか？',
        onConfirm: () async {
          await runMutationWithFeedback(
            execute: () => managementNotifier.deleteGroup(
              groupWithMembers.id,
              expectedVersion: groupWithMembers.version,
            ),
            successMessage: 'グループを削除しました',
            failureMessage: '削除に失敗しました',
          );
        },
      );
    }

    Future<void> showAddGroupDialog() async {
      final group = GroupDto(
        id: '',
        ownerId: currentMember.id,
        name: '',
        members: const [],
      );
      final availableMembers = await getAvailableMembersForEdit();
      if (!context.mounted || availableMembers == null) {
        return;
      }

      await showDialog(
        barrierDismissible: false,
        context: context,
        builder: (_) => GroupEditModal(
          group: group,
          availableMembers: availableMembers,
          currentMember: currentMember,
          onSave: (group) => runMutationWithFeedback(
            execute: () => managementNotifier.createGroup(group),
            successMessage: 'グループを作成しました',
            failureMessage: '作成に失敗しました',
          ),
        ),
      );
    }

    Future<void> showEditGroupDialog(GroupDto groupWithMembers) async {
      final availableMembers = await getAvailableMembersForEdit();
      if (!context.mounted || availableMembers == null) {
        return;
      }

      await showDialog(
        barrierDismissible: false,
        context: context,
        builder: (_) => GroupEditModal(
          group: groupWithMembers,
          availableMembers: availableMembers,
          currentMember: currentMember,
          onSave: (group) => runMutationWithFeedback(
            execute: () => managementNotifier.updateGroup(group),
            successMessage: 'グループを更新しました',
            failureMessage: '更新に失敗しました',
          ),
        ),
      );
    }

    Widget buildHeader() {
      return Container(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const SizedBox(width: 16),
            const Text(
              'グループ管理',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            ElevatedButton.icon(
              onPressed: managementState.hasValue ? showAddGroupDialog : null,
              icon: const Icon(Icons.add),
              label: const Text('グループ追加'),
            ),
          ],
        ),
      );
    }

    Widget buildEmptyState() {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.group_work,
              size: 100,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            SizedBox(height: 16),
            Text(
              '管理しているグループがありません',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'グループを追加してください',
              style: TextStyle(
                fontSize: 16,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    Widget buildGroupCard(int index) {
      final groupWithMembers = managementState.requireValue.groups[index];

      return Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: ListTile(
          leading: CircleAvatar(
            child: Text(groupWithMembers.name.substring(0, 1)),
          ),
          title: Text(groupWithMembers.name),
          trailing: IconButton(
            icon: Icon(
              Icons.delete,
              color: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => showDeleteConfirmDialog(groupWithMembers),
          ),
          onTap: () => showEditGroupDialog(groupWithMembers),
        ),
      );
    }

    Widget buildGroupListView() {
      return ListView.builder(
        itemCount: managementState.requireValue.groups.length,
        itemBuilder: (context, index) => buildGroupCard(index),
      );
    }

    Widget buildGroupListContent() {
      if (managementState.requireValue.groups.isEmpty) {
        return buildEmptyState();
      }
      return RefreshIndicator(
        onRefresh: refreshGroups,
        child: buildGroupListView(),
      );
    }

    Widget buildLoadingState() {
      return const Center(child: CircularProgressIndicator());
    }

    Widget buildBody() {
      if (!managementState.hasValue) {
        if (managementState.hasError) {
          return Column(
            children: [
              buildHeader(),
              const Divider(),
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('グループ一覧を読み込めませんでした'),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: refreshGroups,
                        child: const Text('再試行'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        }
        return buildLoadingState();
      }

      return Column(
        children: [
          buildHeader(),
          const Divider(),
          Expanded(child: buildGroupListContent()),
        ],
      );
    }

    return Container(key: const Key('group_settings'), child: buildBody());
  }
}
