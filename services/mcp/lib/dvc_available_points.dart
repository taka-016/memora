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
    final name = _parseGroupName(arguments['groupName']);
    final month = _parseYearMonth(arguments['yearMonth'], '対象年月');
    return _execute(uid, name, month, {'yearMonth': _yearMonth(month)});
  }

  Future<Map<String, Object>?> executeDetails(
    String uid,
    Map<String, Object?> arguments,
  ) async {
    final name = _parseGroupName(arguments['groupName']);
    final start = _parseYearMonth(arguments['startYearMonth'], '開始年月');
    final end = _parseYearMonth(arguments['endYearMonth'], '終了年月');
    if (end.isBefore(start) ||
        (end.year - start.year) * 12 + end.month - start.month >= 12) {
      throw const FormatException('開始年月から終了年月までを1〜12か月で指定してください。');
    }
    return _execute(uid, name, start, {
      'startYearMonth': _yearMonth(start),
      'endYearMonth': _yearMonth(end),
    }, end: end);
  }

  Future<Map<String, Object>?> _execute(
    String uid,
    String requested,
    DateTime start,
    Map<String, Object> period, {
    DateTime? end,
  }) async {
    final groups = await _loadGroups(uid);
    if (groups.isEmpty) return null;
    final matches = groups.entries
        .where((group) => requested.isEmpty || group.value.trim() == requested)
        .toList();
    if (matches.length != 1) {
      if (requested.isNotEmpty && matches.length > 1) {
        return {'message': '同名のグループが複数あり特定できません。Memoraでグループ名を区別してください。'};
      }
      return {
        ...period,
        'groupNames': groups.values.toSet().toList(),
        'message': matches.isEmpty
            ? '指定した名前の所属グループが見つかりません。候補を示してグループ名を確認してください。'
            : end == null
            ? 'どのグループを照会しますか？候補を示して利用者に確認し、回答後に同じ年月と選んだグループ名で再度照会してください。'
            : 'どのグループを照会しますか？候補を示して利用者に確認し、回答後に同じ期間と選んだグループ名で再度照会してください。',
      };
    }
    final group = matches.single;
    final data = await _loadData(group.key);

    final result = const CalculateDvcPointTableUsecase().execute(
      contracts: data.contracts,
      limitedPoints: data.limitedPoints,
      pointUsages: data.usages,
      startYearMonth: start,
      endYearMonth: end ?? start,
    );
    if (end != null) {
      return {
        ...period,
        'groupName': group.value,
        'contracts': [
          for (final contract in data.contracts)
            {
              'contractId': contract.id,
              'contractName': contract.contractName,
              'contractStartYearMonth': _yearMonth(
                contract.contractStartYearMonth,
              ),
              'contractEndYearMonth': _yearMonth(contract.contractEndYearMonth),
              'useYearStartMonth': contract.useYearStartMonth,
              'annualPoints': contract.annualPoint,
              'limitedPoints': [
                for (final point in data.limitedPoints)
                  if (point.contractId == contract.id &&
                      _monthStart(point.startYearMonth).compareTo(end) <= 0 &&
                      _monthStart(point.endYearMonth).compareTo(start) >= 0)
                    {
                      'sourceId': point.id,
                      'startYearMonth': _yearMonth(point.startYearMonth),
                      'endYearMonth': _yearMonth(point.endYearMonth),
                      'grantedPoints': point.point,
                    },
              ],
            },
        ],
        'months': result.monthlySummaries.map(_monthlyDetails).toList(),
      };
    }
    final points = result.monthlySummaries.first.availablePointsByContract;
    return {
      ...period,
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

Map<String, Object> _monthlyDetails(DvcMonthlyPointSummary summary) {
  final usagesByContract = <String, List<Map<String, Object?>>>{};
  for (final usage in summary.usageDetails) {
    (usagesByContract[usage.contractId] ??= []).add({
      'memo': usage.memo,
      'usedPoints': usage.usedPoint,
    });
  }
  final breakdownsByContract = <String, List<Map<String, Object>>>{};
  for (final breakdown in summary.availableBreakdowns) {
    (breakdownsByContract[breakdown.contractId] ??= []).add({
      'sourceType': breakdown.sourceType.name,
      'sourceId': breakdown.sourceId,
      'useYear': ?breakdown.useYear,
      'availableFrom': '${_yearMonth(breakdown.availableFrom)}-01',
      'expiresOn': _lastDayOfMonth(breakdown.expireAt),
      'remainingPoints': breakdown.remainingPoint,
    });
  }
  return {
    'yearMonth': _yearMonth(summary.yearMonth),
    'availablePoints': summary.availablePoint,
    'registeredUsagePoints': summary.usedPoint,
    'contracts': {
      for (final entry in summary.availablePointsByContract.entries)
        entry.key: {
          'availablePoints': entry.value,
          'usages': usagesByContract[entry.key] ?? [],
          'breakdowns': breakdownsByContract[entry.key] ?? [],
        },
    },
  };
}

String _parseGroupName(Object? name) {
  if (name != null && name is! String) {
    throw const FormatException('グループ名を文字列で指定してください。');
  }
  return (name as String?)?.trim() ?? '';
}

DateTime _parseYearMonth(Object? value, String label) {
  if (value is! String ||
      value.length != 7 ||
      !RegExp(r'^[0-9]{4}-(0[1-9]|1[0-2])$').hasMatch(value) ||
      value.startsWith('0000')) {
    throw FormatException('${label}をYYYY-MM形式で指定してください。');
  }
  return DateTime(
    int.parse(value.substring(0, 4)),
    int.parse(value.substring(5)),
  );
}

DateTime _monthStart(DateTime date) => DateTime(date.year, date.month);

String _yearMonth(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}';

String _lastDayOfMonth(DateTime date) =>
    '${_yearMonth(date)}-${DateTime.utc(date.year, date.month + 1, 0).day}';
