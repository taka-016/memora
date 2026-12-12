import 'dart:convert';
import 'dart:io';

import 'package:memora_core/application/dtos/dvc/dvc_limited_point_dto.dart';
import 'package:memora_core/application/dtos/dvc/dvc_point_contract_dto.dart';
import 'package:memora_core/application/dtos/dvc/dvc_point_usage_dto.dart';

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
      final [contracts, usages, limitedPoints] = await Future.wait([
        _documents('dvc_point_contracts', groupId, token),
        _documents('dvc_point_usages', groupId, token),
        _documents('dvc_limited_points', groupId, token),
      ]);

      return DvcPointData(
        contracts: [
          for (final doc in contracts)
            DvcPointContractDto(
              id: doc.id,
              groupId: groupId,
              contractName: doc.text('contractName') ?? '',
              contractStartYearMonth: doc.date('contractStartYearMonth'),
              contractEndYearMonth: doc.date('contractEndYearMonth'),
              useYearStartMonth: doc.integer('useYearStartMonth'),
              annualPoint: doc.integer('annualPoint'),
            ),
        ],
        usages: [
          for (final doc in usages)
            DvcPointUsageDto(
              id: doc.id,
              groupId: groupId,
              contractId: doc.text('contractId')!,
              usageYearMonth: doc.date('usageYearMonth'),
              usedPoint: doc.integer('usedPoint'),
              memo: doc.text('memo'),
            ),
        ],
        limitedPoints: [
          for (final doc in limitedPoints)
            DvcLimitedPointDto(
              id: doc.id,
              groupId: groupId,
              contractId: doc.text('contractId')!,
              startYearMonth: doc.date('startYearMonth'),
              endYearMonth: doc.date('endYearMonth'),
              point: doc.integer('point'),
              memo: doc.text('memo'),
            ),
        ],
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
          'where': {
            'fieldFilter': {
              'field': {'fieldPath': field},
              'op': 'EQUAL',
              'value': {'stringValue': value},
            },
          },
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
}

class _Document {
  const _Document(this.id, this.fields);

  final String id;
  final Map<String, dynamic> fields;

  String? text(String field) => fields[field]?['stringValue'] as String?;

  int integer(String field) {
    final value = fields[field];
    final integer = value?['integerValue'] as String?;
    if (integer != null) return int.parse(integer);
    return (value?['doubleValue'] as num?)?.toInt() ?? 0;
  }

  DateTime date(String field) {
    final timestamp = fields[field]?['timestampValue'] as String?;
    return timestamp == null
        ? DateTime.fromMillisecondsSinceEpoch(0)
        : DateTime.parse(timestamp).toLocal();
  }
}
