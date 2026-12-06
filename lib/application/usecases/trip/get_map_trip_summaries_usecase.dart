import 'package:memora/application/dtos/trip/trip_entry_dto.dart';
import 'package:memora/application/queries/trip/map_trip_summary_query_service.dart';
import 'package:memora/core/time/app_clock.dart';

class GetMapTripSummariesUsecase {
  GetMapTripSummariesUsecase(this._query, this._clock);

  static const _cacheLifetime = Duration(minutes: 15);
  final MapTripSummaryQueryService _query;
  final AppClock _clock;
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
    final expiry = cached?.expiresAt;
    if (cached != null && (expiry == null || expiry.isAfter(_clock.now()))) {
      return cached.future;
    }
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
      if (_summaries[key] == request) {
        if (result.isComplete) {
          request.expiresAt = _clock.now().add(_cacheLifetime);
        } else {
          _summaries.remove(key);
        }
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
  DateTime? expiresAt;
}
