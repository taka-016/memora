import 'package:memora_core/application/dtos/dvc/dvc_point_contract_dto.dart';
import 'package:memora_mcp/dvc_available_points.dart';
import 'package:test/test.dart';

void main() {
  test('指定されたグループと年月の契約別利用可能数を返す', () async {
    final tool = DvcAvailablePoints((uid, groupId) async {
      expect(uid, 'user-1');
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
    });

    expect(
      await tool.execute('user-1', {
        'groupId': 'group-1',
        'yearMonth': '2026-06',
      }),
      {
        'yearMonth': '2026-06',
        'contracts': [
          {'contractName': '契約A', 'availablePoints': 100},
        ],
      },
    );
  });

  test('不正な年月ではDVCデータを取得しない', () async {
    final tool = DvcAvailablePoints((_, _) async => fail('データ取得が呼ばれた'));

    for (final value in [
      '2026-13',
      '2026-00',
      '2026-1',
      '0000-01',
      '2026-01\n',
    ]) {
      await expectLater(
        tool.execute('user-1', {'groupId': 'group-1', 'yearMonth': value}),
        throwsFormatException,
      );
    }
  });

  test('参照権限がない場合は結果を返さない', () async {
    final tool = DvcAvailablePoints((_, _) async => null);

    expect(
      await tool.execute('user-1', {
        'groupId': 'group-1',
        'yearMonth': '2026-06',
      }),
      isNull,
    );
  });
}
