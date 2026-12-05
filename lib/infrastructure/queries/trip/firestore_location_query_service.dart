import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:memora/application/dtos/trip/location_bounds.dart';
import 'package:memora/application/dtos/trip/location_dto.dart';
import 'package:memora/application/queries/trip/location_query_service.dart';
import 'package:memora/infrastructure/mappers/trip/firestore_location_mapper.dart';

class FirestoreLocationQueryService implements LocationQueryService {
  FirestoreLocationQueryService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Future<List<LocationDto>> getLocationsInBounds(
    String groupId,
    LocationBounds bounds,
  ) async {
    final query = _firestore
        .collection('locations')
        .where('groupId', isEqualTo: groupId)
        .where('latitude', isGreaterThanOrEqualTo: bounds.south)
        .where('latitude', isLessThanOrEqualTo: bounds.north);
    final snapshots = await Future.wait([
      for (final range in bounds.splitAtDateLine())
        query
            .where('longitude', isGreaterThanOrEqualTo: range.west)
            .where('longitude', isLessThanOrEqualTo: range.east)
            .get(const GetOptions(source: Source.server)),
    ]);
    return [
      for (final snapshot in snapshots)
        ...snapshot.docs.map(FirestoreLocationMapper.fromFirestore),
    ];
  }
}
