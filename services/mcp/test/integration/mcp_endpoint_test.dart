import 'dart:convert';
import 'dart:io';

import 'package:memora_mcp/dvc_available_points.dart';
import 'package:memora_mcp/mcp_endpoint.dart';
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
    final endpoint = McpEndpoint(
      resource: Uri.parse('https://example.invalid/mcp'),
      verifyToken: (token) async => token == 'token' ? 'user-1' : null,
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
          return const DvcPointData(
            contracts: [],
            usages: [],
            limitedPoints: [],
          );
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
      Map<String, Object?>? params,
    }) async {
      final request = await client.post('127.0.0.1', server.port, '/mcp');
      request.headers.contentType = ContentType.json;
      request.headers.set('accept', 'application/json, text/event-stream');
      if (authenticated) request.headers.set('authorization', 'Bearer token');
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
    final (_, list) = await post('tools/list');
    expect(list?['result']['tools'].single['name'], 'get_dvc_available_points');
    final schema = list?['result']['tools'].single['inputSchema'];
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
      'contracts': [],
    });
  });
}
