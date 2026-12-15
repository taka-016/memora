import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memora/application/usecases/member/membership_operation.dart';
import 'package:memora/presentation/notifiers/member/membership_notifier.dart';

import '../../../../helpers/test_exception.dart';

void main() {
  test('保存済みで閉じた後の同じ作成操作は元の操作IDで結果を確認する', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final notifier = container.read(membershipNotifierProvider.notifier);
    final calls = <String>[];
    MembershipOperation create(String id) => MembershipOperation(
      'createGroup',
      {
        'targetId': id,
        'operationId': id,
        'changes': {'name': '家族'},
      },
      call: (name, data) async {
        calls.add('$name:${data['operationId']}');
        return {
          'status': 'completed',
          'groupIds': ['g'],
        };
      },
      refresh: () async {
        if (calls.length == 1) throw TestException();
        return {'g'};
      },
    );
    final original = notifier.run(create('one'));
    await pumpEventQueue();
    notifier.close();
    await expectLater(original, throwsA(isA<MembershipDeferred>()));
    await notifier.run(create('two'));
    expect(calls, ['createGroup:one', 'getMembershipOperation:one']);
  });

  testWidgets('確認を閉じた後の遅延応答では未保存でも送信しない', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final notifier = container.read(membershipNotifierProvider.notifier);
    final waiting = Completer<Map<String, dynamic>>();
    var writes = 0;
    final result = notifier.run(
      MembershipOperation(
        'createGroup',
        {'operationId': 'one'},
        call: (name, data) async {
          if (name == 'getMembershipOperation') return waiting.future;
          writes++;
          throw TestException();
        },
        refresh: () async => {},
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 30));
    notifier.close();
    await expectLater(result, throwsA(isA<MembershipDeferred>()));
    waiting.completeError(const OperationMissing());
    await tester.pump();
    expect(writes, 1);
  });

  testWidgets('保存後に所属反映が遅れたら30秒で待機を終え、再確認で同じ操作を完了する', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final notifier = container.read(membershipNotifierProvider.notifier);
    final waiting = Completer<Map<String, dynamic>>();
    var attempts = 0;
    final result = notifier.run(
      MembershipOperation(
        'createGroup',
        {'operationId': 'one'},
        call: (name, data) async {
          expectSync(data['operationId'], 'one');
          if (attempts++ == 0) return {'status': 'pending'};
          expectSync(name, 'getMembershipOperation');
          if (attempts == 2) return waiting.future;
          return {'status': 'completed'};
        },
        refresh: () async => fail('本人変更なし'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 30));
    expectSync(
      container.read(membershipNotifierProvider),
      MembershipState.pending,
    );
    notifier.retry();
    await tester.pump();
    expectSync((await result)['status'], 'completed');
    expectSync(
      container.read(membershipNotifierProvider),
      MembershipState.completed,
    );
    waiting.complete({'status': 'pending'});
  });

  test('保存拒否と通信断で保存結果が未確認の状態を区別する', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final notifier = container.read(membershipNotifierProvider.notifier);
    final op = MembershipOperation(
      'saveMember',
      {'operationId': 'id'},
      call: (_, _) async => throw const SaveRejected('競合'),
      refresh: () async => {},
    );
    await expectLater(notifier.run(op), throwsA(isA<SaveRejected>()));
    expectSync(
      container.read(membershipNotifierProvider),
      MembershipState.failed,
    );
    final unknown = notifier.run(
      MembershipOperation(
        'saveMember',
        {'operationId': 'id2'},
        call: (_, _) async => throw TestException(),
        refresh: () async => {},
      ),
    );
    await pumpEventQueue();
    expectSync(
      container.read(membershipNotifierProvider),
      MembershipState.unknown,
    );
    notifier.close();
    await expectLater(unknown, throwsA(isA<MembershipDeferred>()));
  });
}
