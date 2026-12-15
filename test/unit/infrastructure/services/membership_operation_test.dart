import 'package:flutter_test/flutter_test.dart';
import 'package:memora/application/usecases/member/membership_operation.dart';

import '../../../helpers/test_exception.dart';

void main() {
  for (final saved in [true, false]) {
    test('通信断後に同じ操作IDで結果を確認し、保存済み=$saved に応じて再送する', () async {
      final calls = <String>[];
      final input = {
        'operationId': 'operation',
        'targetId': 'g',
        'changes': {'name': '家族'},
      };
      var refreshed = 0;
      final operation = MembershipOperation(
        'createGroup',
        input,
        call: (name, data) async {
          calls.add(name);
          expect(data['operationId'], 'operation');
          if (name == 'createGroup') expect(data, input);
          if (calls.length == 1) throw TestException();
          if (!saved && calls.length == 2) throw const OperationMissing();
          return {
            'status': 'completed',
            'targetId': 'g',
            'groupIds': ['g', 'other'],
          };
        },
        refresh: () async {
          refreshed++;
          return {'other', 'g'};
        },
      );
      expect((await operation.check())?['targetId'], 'g');
      expect(calls, [
        'createGroup',
        'getMembershipOperation',
        if (!saved) 'createGroup',
      ]);
      expect(refreshed, 1);
    });
  }
  test('反映待ちと全所属不一致では保存を繰り返さない', () async {
    var calls = 0;
    final operation = MembershipOperation(
      'deleteGroup',
      {'operationId': 'id'},
      call: (name, data) async {
        if (calls++ == 0) return {'status': 'pending'};
        expect(name, 'getMembershipOperation');
        return {'status': 'completed', 'groupIds': []};
      },
      refresh: () async => {'stale'},
    );
    expect(await operation.check(), isNull);
    expect(operation.saved, isTrue);
    expect(await operation.check(), isNull);
  });
  test('本人の所属変更がなければトークンを更新しない', () async {
    final operation = MembershipOperation(
      'saveMember',
      {'operationId': 'id'},
      call: (_, _) async => {'status': 'completed'},
      refresh: () async => fail('更新不要'),
    );
    expect(await operation.check(), isNotNull);
  });
}
