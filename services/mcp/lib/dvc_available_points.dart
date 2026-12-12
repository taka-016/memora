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
  const DvcAvailablePoints(this._loadAuthorizedData);

  final Future<DvcPointData?> Function(String uid, String groupId)
  _loadAuthorizedData;

  Future<Map<String, Object>?> execute(
    String uid,
    Map<String, Object?> arguments,
  ) async {
    final groupId = arguments['groupId'];
    final yearMonth = arguments['yearMonth'];
    if (groupId is! String || groupId.trim().isEmpty) {
      throw const FormatException('グループIDを指定してください。');
    }
    if (yearMonth is! String ||
        yearMonth.length != 7 ||
        !RegExp(r'^[0-9]{4}-(0[1-9]|1[0-2])$').hasMatch(yearMonth) ||
        yearMonth.startsWith('0000')) {
      throw const FormatException('対象年月をYYYY-MM形式で指定してください。');
    }

    final data = await _loadAuthorizedData(uid, groupId);
    if (data == null) return null;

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
