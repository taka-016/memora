import '../../application/dtos/dvc/dvc_point_contract_dto.dart';
import '../../application/dtos/dvc/dvc_point_usage_dto.dart';
import '../../application/dtos/dvc/dvc_limited_point_dto.dart';

class DvcFirestoreMapper {
  static final _defaultDate = DateTime.fromMillisecondsSinceEpoch(0);

  static const _japanOffset = Duration(hours: 9);

  static DateTime _date(Object? value) {
    if (value is! DateTime) return _defaultDate;
    final japanTime = value.toUtc().add(_japanOffset);
    return DateTime(japanTime.year, japanTime.month);
  }

  static DateTime toStoredYearMonth(DateTime yearMonth) =>
      DateTime.utc(yearMonth.year, yearMonth.month).subtract(_japanOffset);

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
      contractStartYearMonth: _date(data['contractStartYearMonth']),
      contractEndYearMonth: _date(data['contractEndYearMonth']),
      useYearStartMonth: _int(data['useYearStartMonth']),
      annualPoint: _int(data['annualPoint']),
    );
  }

  static DvcPointUsageDto fromPointUsage(String id, Map<String, Object?> data) {
    return DvcPointUsageDto(
      id: id,
      groupId: data['groupId'] as String? ?? '',
      contractId: data['contractId'] as String,
      usageYearMonth: _date(data['usageYearMonth']),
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
      startYearMonth: _date(data['startYearMonth']),
      endYearMonth: _date(data['endYearMonth']),
      point: _int(data['point']),
      memo: data['memo'] is String ? data['memo'] as String : null,
    );
  }
}
