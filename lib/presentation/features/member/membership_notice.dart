import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:memora/presentation/notifiers/member/membership_notifier.dart';

class MembershipNotice extends ConsumerWidget {
  const MembershipNotice({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(membershipNotifierProvider);
    final notifier = ref.read(membershipNotifierProvider.notifier);
    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        if (status == MembershipState.pending ||
            status == MembershipState.unknown) ...[
          const ModalBarrier(dismissible: false, color: Colors.black54),
          AlertDialog(
            title: Text(
              status == MembershipState.pending
                  ? '保存済み・所属の反映待ち'
                  : '保存結果を確認できません',
            ),
            content: const Text('通信状態を確認して再確認してください。未保存の場合だけ同じ内容を送信します。'),
            actions: [
              TextButton(onPressed: notifier.close, child: const Text('閉じる')),
              TextButton(onPressed: notifier.retry, child: const Text('再確認')),
            ],
          ),
        ],
      ],
    );
  }
}
