import 'package:memora_core/application/dtos/dvc/dvc_limited_point_dto.dart';
import 'package:memora_core/application/dtos/dvc/dvc_point_contract_dto.dart';
import 'package:memora_core/application/dtos/dvc/dvc_point_usage_dto.dart';
import 'package:memora_core/application/usecases/dvc/calculate_dvc_point_table_usecase.dart';

class DvcPointData {
  const DvcPointData({
    required this.contracts,
    required this.usages,
    required this.limitedPoints,
  });

  final List<DvcPointContractDto> contracts;
  final List<DvcPointUsageDto> usages;
  final List<DvcLimitedPointDto> limitedPoints;
}

class DvcAvailablePoints {
  const DvcAvailablePoints(this._loadGroups, this._loadData);

  final Future<Map<String, String>> Function(String uid) _loadGroups;
  final Future<DvcPointData> Function(String groupId) _loadData;

  Future<Map<String, Object>?> execute(
    String uid,
    Map<String, Object?> arguments,
  ) async {
    if (arguments.containsKey('groupId')) {
      throw const FormatException('グループ名で指定してください。');
    }
    final name = arguments['groupName'];
    final yearMonth = arguments['yearMonth'];
    if (name != null && name is! String) {
      throw const FormatException('グループ名を文字列で指定してください。');
    }
    if (yearMonth is! String ||
        yearMonth.length != 7 ||
        !RegExp(r'^[0-9]{4}-(0[1-9]|1[0-2])$').hasMatch(yearMonth) ||
        yearMonth.startsWith('0000')) {
      throw const FormatException('対象年月をYYYY-MM形式で指定してください。');
    }

    final groups = await _loadGroups(uid);
    if (groups.isEmpty) return null;
    final requested = (name as String?)?.trim() ?? '';
    final matches = groups.entries
        .where((group) => requested.isEmpty || group.value.trim() == requested)
        .toList();
    if (matches.length != 1) {
      if (requested.isNotEmpty && matches.length > 1) {
        return {'message': '同名のグループが複数あり特定できません。Memoraでグループ名を区別してください。'};
      }
      return {
        'yearMonth': yearMonth,
        'groupNames': groups.values.toSet().toList(),
        'message': matches.isEmpty
            ? '指定した名前の所属グループが見つかりません。候補を示してグループ名を確認してください。'
            : 'どのグループを照会しますか？候補を示して利用者に確認し、回答後に同じ年月と選んだグループ名で再度照会してください。',
      };
    }
    final group = matches.single;
    final data = await _loadData(group.key);

    final month = DateTime(
      int.parse(yearMonth.substring(0, 4)),
      int.parse(yearMonth.substring(5)),
    );
    final result = const CalculateDvcPointTableUsecase().execute(
      contracts: data.contracts,
      limitedPoints: data.limitedPoints,
      pointUsages: data.usages,
      startYearMonth: month,
      endYearMonth: month,
    );
    final points = result.monthlySummaries.first.availablePointsByContract;
    return {
      'yearMonth': yearMonth,
      'groupName': group.value,
      'contracts': [
        for (final contract in data.contracts)
          {
            'contractName': contract.contractName,
            'availablePoints': points[contract.id] ?? 0,
          },
      ],
    };
  }
}
