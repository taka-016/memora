import '../../application/dtos/dvc/dvc_point_contract_dto.dart';
import '../../application/dtos/dvc/dvc_point_usage_dto.dart';
import '../../application/dtos/dvc/dvc_limited_point_dto.dart';

class DvcFirestoreMapper {
  static final _defaultDate = DateTime.fromMillisecondsSinceEpoch(0);

  static DateTime _date(Object? value) =>
      value is DateTime ? value : _defaultDate;
  static int _int(Object? value) => value is num ? value.toInt() : 0;

  static DvcPointContractDto fromPointContract(
    String id,
    Map<String, Object?> data,
  ) {
    return DvcPointContractDto(
      version: data['version'] as int?,
      id: id,
      groupId: data['groupId'] as String? ?? '',
      contractName: data['contractName'] as String? ?? '',
      contractStartYearMonth:
          _date(data['contractStartYearMonth']) ?? _defaultDate,
      contractEndYearMonth: _date(data['contractEndYearMonth']) ?? _defaultDate,
      useYearStartMonth: _int(data['useYearStartMonth']),
      annualPoint: _int(data['annualPoint']),
    );
  }

  static DvcPointUsageDto fromPointUsage(String id, Map<String, Object?> data) {
    return DvcPointUsageDto(
      id: id,
      groupId: data['groupId'] as String? ?? '',
      contractId: data['contractId'] as String,
      usageYearMonth: _date(data['usageYearMonth']) ?? _defaultDate,
      usedPoint: _int(data['usedPoint']),
      memo: data['memo'] as String?,
    );
  }

  static DvcLimitedPointDto fromLimitedPoint(
    String id,
    Map<String, Object?> data,
  ) {
    return DvcLimitedPointDto(
      id: id,
      groupId: data['groupId'] as String? ?? '',
      contractId: data['contractId'] as String,
      startYearMonth: _date(data['startYearMonth']) ?? _defaultDate,
      endYearMonth: _date(data['endYearMonth']) ?? _defaultDate,
      point: _int(data['point']),
      memo: data['memo'] is String ? data['memo'] as String : null,
    );
  }
}
