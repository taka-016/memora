import 'dart:convert';
import 'dart:io';

import 'package:memora_core/application/dtos/dvc/dvc_limited_point_dto.dart';
import 'package:memora_core/application/dtos/dvc/dvc_point_contract_dto.dart';
import 'package:memora_core/application/dtos/dvc/dvc_point_usage_dto.dart';
import 'package:memora_mcp/calendar_events.dart';
import 'package:memora_mcp/dvc_available_points.dart';
import 'package:memora_mcp/mcp_endpoint.dart';
import 'package:memora_mcp/shopping_list.dart';
import 'package:memora_mcp/trip_tasks.dart';
import 'package:memora_mcp/firestore_dvc_data.dart';
import 'package:test/test.dart';

void main() {
  test('認証済みのMCPクライアントがツールを検出して呼び出せる', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final client = HttpClient();
    addTearDown(() async {
      client.close(force: true);
      await server.close(force: true);
    });
    final unavailableClient = HttpClient()..close();
    var calendarReads = 0;
    final endpoint = McpEndpoint(
      resource: Uri.parse('https://example.invalid/mcp'),
      verifyToken: (token) async => token == 'token' ? 'user-1' : null,
      calendar: CalendarEvents(
        (uid) async {
          expect(uid, 'user-1');
          return {'group-1': '家族'};
        },
        (groupId, source, period, zone) async {
          expect(groupId, 'group-1');
          expect(zone, 'Asia/Tokyo');
          calendarReads++;
          return [];
        },
      ),
      tripTasks: TripTasks(
        (_) async => {'group-1': '家族'},
        (_, _) async => fail('不正な旅行IDで読み取った'),
      ),
      shoppingList: ShoppingList(
        (_) async => {'group-1': '家族'},
        FirestoreDvcData(
          client: unavailableClient,
          runQuery: Uri.parse('https://example.invalid/'),
          accessToken: () async => fail('買い物リストの取得が呼ばれた'),
        ),
      ),
      tool: DvcAvailablePoints(
        (uid) async {
          expect(uid, 'user-1');
          return {'group-1': '家族', 'group-offline': '旅行'};
        },
        (groupId) async {
          if (groupId == 'group-offline') {
            await unavailableClient.getUrl(
              Uri.parse('https://example.invalid/'),
            );
          }
          expect(groupId, 'group-1');
          return _pointData();
        },
      ),
    );
    server.listen((request) async {
      await endpoint.handle(request);
      await request.response.close();
    });
    Future<(int, Map<String, dynamic>?)> post(
      String method, {
      bool authenticated = true,
      String token = 'token',
      Map<String, Object?>? params,
    }) async {
      final request = await client.post('127.0.0.1', server.port, '/mcp');
      request.headers.contentType = ContentType.json;
      request.headers.set('accept', 'application/json, text/event-stream');
      if (authenticated) request.headers.set('authorization', 'Bearer $token');
      request.write(
        jsonEncode({
          'jsonrpc': '2.0',
          'id': 1,
          'method': method,
          'params': ?params,
        }),
      );
      final response = await request.close();
      final body = await utf8.decoder.bind(response).join();
      return (
        response.statusCode,
        body.isEmpty ? null : jsonDecode(body) as Map<String, dynamic>,
      );
    }

    expect((await post('tools/list', authenticated: false)).$1, 401);
    final (_, init) = await post(
      'initialize',
      params: {'protocolVersion': '2025-11-25'},
    );
    expect(init?['result']['protocolVersion'], '2025-11-25');
    expect((await post('tools/list', token: 'old-token')).$1, 401);
    final (_, list) = await post('tools/list');
    final tools = {
      for (final tool in list?['result']['tools']) tool['name']: tool,
    };
    expect(
      tools['get_trip_tasks']?['description'],
      contains('dueDateはUTCの日時。締切日は利用者の表示地域に変換してから日付を読み取る。'),
    );
    expect(tools['get_trip_tasks']?['annotations']['readOnlyHint'], isTrue);
    expect(tools['get_shopping_list']?['annotations']['readOnlyHint'], isTrue);
    final (_, invalidTrip) = await post(
      'tools/call',
      params: {'name': 'get_trip_tasks', 'arguments': {}},
    );
    expect(invalidTrip?['result']['isError'], isTrue);
    final schema = tools['get_dvc_available_points']['inputSchema'];
    expect(tools['get_calendar_events']?['inputSchema']['required'], [
      'startDate',
      'endDate',
      'timeZone',
    ]);
    Future<Map<String, dynamic>> callCalendar(
      Map<String, Object?> input,
    ) async {
      final (_, body) = await post(
        'tools/call',
        params: {'name': 'get_calendar_events', 'arguments': input},
      );
      return body!['result'] as Map<String, dynamic>;
    }

    final calendarInput = {
      'startDate': '2026-02-01',
      'endDate': '2026-02-28',
      'timeZone': 'Asia/Tokyo',
    };
    for (final invalid in [
      {'endDate': '2026-02-29'},
      {'endDate': '2026-01-31'},
      {'timeZone': '未知の地域'},
    ]) {
      expect(
        (await callCalendar({...calendarInput, ...invalid}))['isError'],
        isTrue,
      );
    }
    expect(calendarReads, 0);
    final calendarResult =
        (await callCalendar(calendarInput))['structuredContent'] as Map;
    expect(calendarResult['groupName'], '家族');
    for (final kind in ['events', 'trips', 'itineraryItems']) {
      expect(calendarResult[kind], {'status': 'ok', 'items': []});
    }
    expect(calendarReads, 3);
    expect(tools['get_dvc_point_details']?['inputSchema']['required'], [
      'startYearMonth',
      'endYearMonth',
    ]);
    expect(schema['required'], ['yearMonth']);
    expect(
      schema['properties'].keys,
      unorderedEquals(['groupName', 'yearMonth']),
    );
    final (_, choice) = await post(
      'tools/call',
      params: {
        'name': 'get_dvc_available_points',
        'arguments': {'yearMonth': '2026-06'},
      },
    );
    expect(choice?['result']['structuredContent']['groupNames'], ['家族', '旅行']);
    final (_, call) = await post(
      'tools/call',
      params: {
        'name': 'get_dvc_available_points',
        'arguments': {'groupName': '家族', 'yearMonth': '2026-06'},
      },
    );
    final (_, failedCall) = await post(
      'tools/call',
      params: {
        'name': 'get_dvc_available_points',
        'arguments': {'groupName': '旅行', 'yearMonth': '2026-06'},
      },
    );
    expect(failedCall?['result']['isError'], isTrue);
    expect(call?['result']['structuredContent'], {
      'yearMonth': '2026-06',
      'groupName': '家族',
      'contracts': [
        {'contractName': '契約A', 'availablePoints': 70},
        {'contractName': '契約B', 'availablePoints': 0},
      ],
    });
    Future<dynamic> details(Map<String, Object?> arguments) async {
      final (_, response) = await post(
        'tools/call',
        params: {'name': 'get_dvc_point_details', 'arguments': arguments},
      );
      return response?['result'];
    }

    final period = {'startYearMonth': '2026-06', 'endYearMonth': '2026-07'};
    final candidates = await details(period);
    expect(candidates['structuredContent']['groupNames'], ['家族', '旅行']);
    final response = await details({...period, 'groupName': '家族'});
    final result = response['structuredContent'];
    expect(jsonDecode(response['content'].single['text']), result);
    expect(result['groupName'], '家族');
    expect(result['startYearMonth'], '2026-06');
    expect(result['endYearMonth'], '2026-07');
    expect(result['contracts'].first, {
      'contractId': 'a',
      'contractName': '契約A',
      'contractStartYearMonth': '2026-01',
      'contractEndYearMonth': '2026-12',
      'useYearStartMonth': 1,
      'annualPoints': 100,
      'limitedPoints': [
        {
          'sourceId': 'limited',
          'startYearMonth': '2026-05',
          'endYearMonth': '2026-06',
          'grantedPoints': 20,
        },
      ],
    });
    final months = result['months'] as List<dynamic>;
    expect(months.map((month) => month['yearMonth']), ['2026-06', '2026-07']);
    expect(months.map((month) => month['availablePoints']), [70, -30]);
    expect(months.map((month) => month['registeredUsagePoints']), [10, 100]);
    final june = months.first['contracts'];
    expect(june['b'], {'availablePoints': 0, 'usages': [], 'breakdowns': []});
    expect(june['a']['usages'], [
      {'memo': '宿泊', 'usedPoints': 10},
    ]);
    expect(june['a']['breakdowns'], [
      {
        'sourceType': 'limited',
        'sourceId': 'limited',
        'availableFrom': '2026-05-01',
        'expiresOn': '2026-06-30',
        'remainingPoints': 0,
      },
      {
        'sourceType': 'contract',
        'sourceId': 'a',
        'useYear': 2026,
        'availableFrom': '2025-01-01',
        'expiresOn': '2027-12-31',
        'remainingPoints': 70,
      },
    ]);
    expect(months.last['contracts']['a']['availablePoints'], -30);
    expect(
      months.last['contracts']['a']['breakdowns'].single['remainingPoints'],
      0,
    );

    final year = await details({
      'groupName': '家族',
      'startYearMonth': '2026-06',
      'endYearMonth': '2027-05',
    });
    expect(year['structuredContent']['months'], hasLength(12));
    for (final invalid in [
      {'startYearMonth': '2026-06'},
      {'endYearMonth': '2026-07'},
      {...period, 'startYearMonth': '2026-6'},
      {...period, 'endYearMonth': '2026-05'},
      {...period, 'endYearMonth': '2027-06'},
    ]) {
      expect((await details(invalid))['isError'], isTrue);
    }
  });
}

DvcPointData _pointData() {
  final contract = DvcPointContractDto(
    id: 'a',
    groupId: 'group-1',
    contractName: '契約A',
    contractStartYearMonth: DateTime(2026, 1),
    contractEndYearMonth: DateTime(2026, 12),
    useYearStartMonth: 1,
    annualPoint: 100,
  );
  return DvcPointData(
    contracts: [
      contract,
      contract.copyWith(id: 'b', contractName: '契約B', annualPoint: 0),
    ],
    usages: [
      for (final (month, points) in [(5, 40), (6, 10), (7, 100)])
        DvcPointUsageDto(
          id: 'usage-$month',
          groupId: 'group-1',
          contractId: 'a',
          usageYearMonth: DateTime(2026, month),
          usedPoint: points,
          memo: '宿泊',
        ),
    ],
    limitedPoints: [
      for (final (id, start, end) in [('limited', 5, 6), ('outside', 8, 9)])
        DvcLimitedPointDto(
          id: id,
          groupId: 'group-1',
          contractId: 'a',
          startYearMonth: DateTime(2026, start),
          endYearMonth: DateTime(2026, end),
          point: 20,
        ),
    ],
  );
}
