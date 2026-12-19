import 'dart:convert';
import 'dart:io';

import 'package:memora_mcp/dvc_available_points.dart';
import 'package:memora_mcp/firestore_dvc_data.dart';
import 'package:test/test.dart';

void main() {
  test('指定グループの契約・利用履歴・期間限定ポイントから計算する', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final client = HttpClient();
    addTearDown(() async {
      client.close(force: true);
      await server.close(force: true);
    });
    final collections = <String>[];
    final childContracts = <(String, String)>[];
    server.listen((request) async {
      final body = jsonDecode(await utf8.decoder.bind(request).join());
      final query = body['structuredQuery'];
      final collection = query['from'].single['collectionId'] as String;
      final orderField = switch (collection) {
        'dvc_point_contracts' => 'contractName',
        'dvc_point_usages' => 'usageYearMonth',
        'dvc_limited_points' => 'startYearMonth',
        _ => throw StateError('想定外のコレクション'),
      };
      expect(query['orderBy'], [
        {
          'field': {'fieldPath': orderField},
          'direction': 'ASCENDING',
        },
      ]);
      collections.add(collection);
      final filters = query['where']['compositeFilter']?['filters'] as List?;
      final groupFilter = filters?.first ?? query['where']['fieldFilter'];
      expect(filters == null ? groupFilter : groupFilter['fieldFilter'], {
        'field': {'fieldPath': 'groupId'},
        'op': 'EQUAL',
        'value': {'stringValue': 'group-1'},
      });
      final contractId = filters == null
          ? null
          : filters.last['fieldFilter']['value']['stringValue'] as String;
      if (contractId != null) {
        expect(
          filters!.last['fieldFilter']['field']['fieldPath'],
          'contractId',
        );
        childContracts.add((collection, contractId));
      }
      final fields = <String, Object>{
        'groupId': {'stringValue': 'group-1'},
        ...switch (collection) {
          'dvc_point_contracts' => {
            'contractName': {'stringValue': '契約A'},
            'contractStartYearMonth': {
              'timestampValue': '2026-01-01T12:00:00Z',
            },
            'contractEndYearMonth': {'timestampValue': '2026-12-01T12:00:00Z'},
            'useYearStartMonth': {'integerValue': '1'},
            'annualPoint': {'integerValue': '100'},
          },
          'dvc_point_usages' => {
            'contractId': {'stringValue': contractId},
            'usageYearMonth': {'timestampValue': '2026-02-01T12:00:00Z'},
            'usedPoint': {
              'integerValue': contractId == 'contract-1' ? '15' : '45',
            },
          },
          'dvc_limited_points' => {
            'contractId': {'stringValue': contractId},
            'startYearMonth': {'timestampValue': '2026-06-01T12:00:00Z'},
            'endYearMonth': {'timestampValue': '2026-07-01T12:00:00Z'},
            'point': {'integerValue': '20'},
          },
          _ => throw StateError('想定外のコレクション'),
        },
      };
      final id = collection == 'dvc_point_contracts'
          ? 'contract-1'
          : 'record-1';
      request.response.write(
        jsonEncode([
          {
            'document': {'name': 'documents/$collection/$id', 'fields': fields},
          },
          if (collection == 'dvc_point_contracts')
            {
              'document': {
                'name': 'documents/$collection/contract-2',
                'fields': {
                  ...fields,
                  'contractName': {'stringValue': '契約B'},
                },
              },
            },
        ]),
      );
      await request.response.close();
    });
    final data = FirestoreDvcData(
      client: client,
      runQuery: Uri.http('127.0.0.1:${server.port}', '/documents:runQuery'),
      accessToken: () async => 'test-token',
    );
    final tool = DvcAvailablePoints((_) async => {'group-1': '家族'}, data.load);
    expect(
      await tool.execute('user-1', {'groupName': '家族', 'yearMonth': '2026-06'}),
      {
        'yearMonth': '2026-06',
        'groupName': '家族',
        'contracts': [
          {'contractName': '契約A', 'availablePoints': 105},
          {'contractName': '契約B', 'availablePoints': 75},
        ],
      },
    );
    expect(
      childContracts,
      unorderedEquals([
        ('dvc_point_usages', 'contract-1'),
        ('dvc_point_usages', 'contract-2'),
        ('dvc_limited_points', 'contract-1'),
        ('dvc_limited_points', 'contract-2'),
      ]),
    );
    expect(
      collections,
      unorderedEquals([
        'dvc_point_contracts',
        'dvc_point_usages',
        'dvc_point_usages',
        'dvc_limited_points',
        'dvc_limited_points',
      ]),
    );
  });

  test('契約がないグループでは契約一覧だけを取得する', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final client = HttpClient();
    addTearDown(() async {
      client.close(force: true);
      await server.close(force: true);
    });
    final collections = <String>[];
    server.listen((request) async {
      final body = jsonDecode(await utf8.decoder.bind(request).join());
      collections.add(
        body['structuredQuery']['from'].single['collectionId'] as String,
      );
      request.response.write('[]');
      await request.response.close();
    });
    final data = FirestoreDvcData(
      client: client,
      runQuery: Uri.http('127.0.0.1:${server.port}', '/documents:runQuery'),
      accessToken: () async => 'test-token',
    );

    final result = await data.load('group-1');

    expect(result.contracts, isEmpty);
    expect(result.usages, isEmpty);
    expect(result.limitedPoints, isEmpty);
    expect(collections, ['dvc_point_contracts']);
  });
}
