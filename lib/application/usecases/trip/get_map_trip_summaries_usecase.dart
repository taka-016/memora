import 'package:memora/application/dtos/trip/trip_entry_dto.dart';
import 'package:memora/application/queries/trip/map_trip_summary_query_service.dart';
import 'package:memora/core/time/app_clock.dart';

class GetMapTripSummariesUsecase {
  GetMapTripSummariesUsecase(this._query, AppClock clock);

  final MapTripSummaryQueryService _query;
  final _summaries = <(String, String), _TripSummaryRequest>{};

  Future<List<TripEntryDto>> execute(
    String groupId,
    Set<String> tripIds,
  ) async {
    final results = await Future.wait(
      tripIds.map((tripId) => _getSummary((groupId, tripId))),
    );
    return results.nonNulls.toList()..sort((a, b) {
      final first = a.startDate;
      final second = b.startDate;
      final dateOrder = first == null
          ? (second == null ? 0 : -1)
          : (second == null ? 1 : first.compareTo(second));
      return dateOrder == 0 ? a.id.compareTo(b.id) : dateOrder;
    });
  }

  void invalidateTrip(String groupId, String tripId) {
    _summaries.remove((groupId, tripId));
  }

  void invalidateGroup(String groupId) {
    _summaries.removeWhere((key, _) => key.$1 == groupId);
  }

  Future<TripEntryDto?> _getSummary((String, String) key) {
    final cached = _summaries[key];
    if (cached != null) return cached.future;
    final request = _TripSummaryRequest();
    _summaries[key] = request;
    request.future = _load(key, request);
    return request.future;
  }

  Future<TripEntryDto?> _load(
    (String, String) key,
    _TripSummaryRequest request,
  ) async {
    try {
      final result = await _query.getTripSummary(key.$1, key.$2);
      if (!result.isComplete && _summaries[key] == request) {
        _summaries.remove(key);
      }
      return result.trip;
    } catch (_) {
      if (_summaries[key] == request) _summaries.remove(key);
      rethrow;
    }
  }
}

class _TripSummaryRequest {
  late final Future<TripEntryDto?> future;
}
