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
    final childContracts = <String>[];
    server.listen((request) async {
      final body = jsonDecode(await utf8.decoder.bind(request).join());
      final query = body['structuredQuery'];
      final collection = query['from'].single['collectionId'] as String;
      collections.add(collection);
      final filters = query['where']['compositeFilter']?['filters'] as List?;
      final groupFilter = filters?.first ?? query['where']['fieldFilter'];
      expect(filters == null ? groupFilter : groupFilter['fieldFilter'], {
        'field': {'fieldPath': 'groupId'},
        'op': 'EQUAL',
        'value': {'stringValue': 'group-1'},
      });
      if (filters != null) {
        childContracts.add(
          filters.last['fieldFilter']['value']['stringValue'] as String,
        );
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
            'contractId': {'stringValue': 'contract-1'},
            'usageYearMonth': {'timestampValue': '2026-02-01T12:00:00Z'},
            'usedPoint': {'integerValue': '15'},
          },
          'dvc_limited_points' => {
            'contractId': {'stringValue': 'contract-1'},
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
        ],
      },
    );
    expect(childContracts, ['contract-1', 'contract-1']);
    expect(
      collections,
      unorderedEquals([
        'dvc_point_contracts',
        'dvc_point_usages',
        'dvc_limited_points',
      ]),
    );
  });
}
