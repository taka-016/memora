import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:memora/application/dtos/trip/location_dto.dart';
import 'package:memora/application/queries/trip/location_query_service.dart';
import 'package:memora/core/models/geographic_bounds.dart';
import 'package:memora/infrastructure/mappers/trip/firestore_location_mapper.dart';

class FirestoreLocationQueryService implements LocationQueryService {
  FirestoreLocationQueryService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Future<LocationDto?> getLatestItineraryLocation(String groupId) async {
    final trips = await _firestore
        .collection('trip_entries')
        .where('groupId', isEqualTo: groupId)
        .orderBy('startDate', descending: true)
        .limit(1)
        .get();
    final trip = trips.docs.firstOrNull;
    if (trip == null) return null;

    final locations = await _firestore
        .collection('locations')
        .where('groupId', isEqualTo: groupId)
        .where('tripId', isEqualTo: trip.id)
        .limit(1)
        .get();
    final location = locations.docs.firstOrNull;
    return location == null
        ? null
        : FirestoreLocationMapper.fromFirestore(location);
  }

  @override
  Future<MapVisitLocationsResult> getLocationsInArea(
    String groupId,
    GeographicBounds area,
  ) async {
    final query = _firestore
        .collection('locations')
        .where('groupId', isEqualTo: groupId)
        .where('latitude', isGreaterThanOrEqualTo: area.south);
    final latitudeQuery = area.north == 90
        ? query.where('latitude', isLessThanOrEqualTo: area.north)
        : query.where('latitude', isLessThan: area.north);
    final longitudeQuery = latitudeQuery.where(
      'longitude',
      isGreaterThanOrEqualTo: area.west,
    );
    final snapshot =
        await (area.east == 180
                ? longitudeQuery.where(
                    'longitude',
                    isLessThanOrEqualTo: area.east,
                  )
                : longitudeQuery.where('longitude', isLessThan: area.east))
            .get();
    return (
      locations: snapshot.docs
          .map(FirestoreLocationMapper.fromFirestore)
          .toList(),
      isComplete:
          !snapshot.metadata.isFromCache && !snapshot.metadata.hasPendingWrites,
    );
  }
}
