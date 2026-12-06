import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:memora/application/queries/trip/location_query_service.dart';
import 'package:memora/core/models/geographic_bounds.dart';
import 'package:memora/infrastructure/mappers/trip/firestore_location_mapper.dart';

class FirestoreLocationQueryService implements LocationQueryService {
  FirestoreLocationQueryService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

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
