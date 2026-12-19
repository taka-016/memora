import 'dart:convert';
import 'dart:io';

import 'package:memora_core/application/queries/order_by.dart';
import 'package:memora_core/application/usecases/dvc/get_dvc_limited_points_usecase.dart';
import 'package:memora_core/application/usecases/dvc/get_dvc_point_contracts_usecase.dart';
import 'package:memora_core/application/usecases/dvc/get_dvc_point_usages_usecase.dart';
import 'package:memora_core/infrastructure/dvc/dvc_firestore_queries.dart';

import 'dvc_available_points.dart';

class FirestoreDvcData {
  const FirestoreDvcData({
    required this.client,
    required this.runQuery,
    required this.accessToken,
  });

  final HttpClient client;
  final Uri runQuery;
  final Future<String> Function() accessToken;

  Future<Map<String, String>> loadGroups(String uid) async {
    final token = await accessToken();
    final members = await _documents(
      'members',
      uid,
      token,
      field: 'accountId',
      limit: 1,
    );
    final member = members.firstOrNull;
    if (member == null) return {};
    final memberships = await _documents(
      'group_members',
      member.id,
      token,
      field: 'memberId',
    );
    final ids = <String>{};
    for (final membership in memberships) {
      final id = membership.text('groupId');
      if (id != null &&
          id.isNotEmpty &&
          !id.contains('/') &&
          id != '.' &&
          id != '..' &&
          membership.id == '$id:${member.id}') {
        ids.add(id);
      }
    }
    final groups = await Future.wait(ids.map((id) => _loadGroup(id, token)));
    return Map.fromEntries(groups.nonNulls);
  }

  Future<MapEntry<String, String>?> _loadGroup(String id, String token) async {
    final segments = runQuery.pathSegments;
    final uri = runQuery.replace(
      pathSegments: [
        ...segments.take(segments.length - 1),
        'documents',
        'groups',
        id,
      ],
    );
    final request = await client.getUrl(uri);
    request.followRedirects = false;
    request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
    final response = await request.close();
    if (response.statusCode == HttpStatus.ok) {
      final document = jsonDecode(await utf8.decoder.bind(response).join());
      return MapEntry(id, document['fields']['name']['stringValue'] as String);
    }
    await response.drain<void>();
    if (response.statusCode == HttpStatus.notFound) return null;
    throw HttpException('Firestoreの読み取りに失敗しました (${response.statusCode})。');
  }

  Future<DvcPointData> load(String groupId) async {
    final token = await accessToken();
    try {
      final queries = DvcFirestoreQueries((collection, filters, orderBy) async {
        final docs = await _runQuery(
          collection,
          filters,
          token,
          orderBy: orderBy,
        );
        return [
          for (final doc in docs) (id: doc.id, fields: doc.decodeFields()),
        ];
      });
      final contracts = await GetDvcPointContractsUsecase(queries)
          .execute(groupId);
      final contractIds = contracts.map((contract) => contract.id).toList();
      final usages = await GetDvcPointUsagesUsecase(queries)
          .execute(groupId, contractIds: contractIds);
      final limitedPoints = await GetDvcLimitedPointsUsecase(queries)
          .execute(groupId, contractIds: contractIds);
      return DvcPointData(
        contracts: contracts,
        usages: usages,
        limitedPoints: limitedPoints,
      );
    } on FormatException {
      throw StateError('Firestoreから有効なDVCデータを取得できませんでした。');
    }
  }

  Future<List<_Document>> _documents(
    String collection,
    String value,
    String token, {
    String field = 'groupId',
    int? limit,
  }) => _runQuery(collection, {field: value}, token, limit: limit);

  Future<List<_Document>> _runQuery(
    String collection,
    Map<String, String> filters,
    String token, {
    List<OrderBy> orderBy = const [],
    int? limit,
  }) async {
    final request = await client.postUrl(runQuery);
    request.followRedirects = false;
    request.headers
      ..contentType = ContentType.json
      ..set(HttpHeaders.authorizationHeader, 'Bearer $token');
    request.write(
      jsonEncode({
        'structuredQuery': {
          'limit': ?limit,
          'from': [
            {'collectionId': collection},
          ],
          'where': _where(filters),
          if (orderBy.isNotEmpty)
            'orderBy': [
              for (final order in orderBy)
                {
                  'field': {'fieldPath': order.field},
                  'direction': order.descending ? 'DESCENDING' : 'ASCENDING',
                },
            ],
        },
      }),
    );
    final response = await request.close();
    if (response.statusCode != HttpStatus.ok) {
      await response.drain<void>();
      throw HttpException('Firestoreの読み取りに失敗しました (${response.statusCode})。');
    }
    final rows = jsonDecode(await utf8.decoder.bind(response).join()) as List;
    return [
      for (final row in rows)
        if (row['document'] case final Map<String, dynamic> document)
          _Document(
            (document['name'] as String).split('/').last,
            document['fields'] as Map<String, dynamic>,
          ),
    ];
  }

  Map<String, Object> _where(Map<String, String> filters) {
    final clauses = [
      for (final entry in filters.entries)
        {
          'fieldFilter': {
            'field': {'fieldPath': entry.key},
            'op': 'EQUAL',
            'value': {'stringValue': entry.value},
          },
        },
    ];
    return clauses.length == 1
        ? clauses.single
        : {
            'compositeFilter': {'op': 'AND', 'filters': clauses},
          };
  }
}

class _Document {
  const _Document(this.id, this.fields);

  final String id;
  final Map<String, dynamic> fields;

  String? text(String field) => fields[field]?['stringValue'] as String?;

  Map<String, Object?> decodeFields() => {
    for (final entry in fields.entries) entry.key: _decodeValue(entry.value),
  };

  Object? _decodeValue(Map<String, dynamic> value) {
    if (value['integerValue'] case final String integer)
      return int.parse(integer);
    if (value['timestampValue'] case final String timestamp) {
      return DateTime.parse(timestamp).toLocal();
    }
    return value['stringValue'] ??
        value['doubleValue'] ??
        value['booleanValue'];
  }
}
