import 'package:memora_core/application/dtos/dvc/dvc_point_contract_dto.dart';
import 'package:memora_mcp/dvc_available_points.dart';
import 'package:test/test.dart';

void main() {
  test('任意のグループID指定を拒否し、解除後は同じ名前でも取得しない', () async {
    var active = true;
    final tool = DvcAvailablePoints(
      (_) async => active ? {'g': '家族'} : {},
      (_) async => fail('記録は取得しない'),
    );
    await expectLater(
      tool.execute('uid', {'yearMonth': '2026-06', 'groupId': 'outside'}),
      throwsFormatException,
    );
    active = false;
    expect(
      await tool.execute('uid', {'yearMonth': '2026-06', 'groupName': '家族'}),
      isNull,
    );
  });

  test('指定されたグループと年月の契約別利用可能数を返す', () async {
    final tool = DvcAvailablePoints(
      (uid) async {
        expect(uid, 'user-1');
        return {'group-1': '家族'};
      },
      (groupId) async {
        expect(groupId, 'group-1');
        return DvcPointData(
          contracts: [
            DvcPointContractDto(
              id: 'contract-1',
              groupId: groupId,
              contractName: '契約A',
              contractStartYearMonth: DateTime(2026, 1),
              contractEndYearMonth: DateTime(2026, 12),
              useYearStartMonth: 1,
              annualPoint: 100,
            ),
          ],
          usages: [],
          limitedPoints: [],
        );
      },
    );

    expect(await tool.execute('user-1', {'yearMonth': '2026-06'}), {
      'yearMonth': '2026-06',
      'groupName': '家族',
      'contracts': [
        {'contractName': '契約A', 'availablePoints': 100},
      ],
    });
  });

  test('不正な年月ではDVCデータを取得しない', () async {
    final tool = DvcAvailablePoints(
      (_) async => fail('所属取得が呼ばれた'),
      (_) async => fail('データ取得が呼ばれた'),
    );

    for (final value in [
      '2026-13',
      '2026-00',
      '2026-1',
      '0000-01',
      '2026-01\n',
    ]) {
      await expectLater(
        tool.execute('user-1', {'yearMonth': value}),
        throwsFormatException,
      );
    }
  });

  test('所属なしでは取得せず、名前の不一致や同名では対象を推測しない', () async {
    final groups = <String, String>{};
    final tool = DvcAvailablePoints(
      (_) async => groups,
      (_) async => fail('取得された'),
    );
    const input = {'yearMonth': '2026-06', 'groupName': '家族'};
    expect(await tool.execute('user', input), isNull);
    groups['a'] = '旅行';
    expect((await tool.execute('user', input))?['groupNames'], ['旅行']);
    groups.addAll({'b': '家族', 'c': '家族'});
    expect((await tool.execute('user', input))?['message'], contains('同名'));
  });
}
