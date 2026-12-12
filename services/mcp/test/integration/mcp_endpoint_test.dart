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
      tool: DvcAvailablePoints((uid, groupId) async {
        expect(uid, 'user-1');
        if (groupId == 'group-offline') {
          await unavailableClient.getUrl(Uri.parse('https://example.invalid/'));
        }
        expect(groupId, 'group-1');
        return const DvcPointData(contracts: [], usages: [], limitedPoints: []);
      }),
    );
    server.listen(endpoint.handle);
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
    final (_, call) = await post(
      'tools/call',
      params: {
        'name': 'get_dvc_available_points',
        'arguments': {'groupId': 'group-1', 'yearMonth': '2026-06'},
      },
    );
    final (_, failedCall) = await post(
      'tools/call',
      params: {
        'name': 'get_dvc_available_points',
        'arguments': {'groupId': 'group-offline', 'yearMonth': '2026-06'},
      },
    );
    expect(failedCall?['result']['isError'], isTrue);
    expect(call?['result']['structuredContent'], {
      'yearMonth': '2026-06',
      'contracts': [],
    });
  });
}
