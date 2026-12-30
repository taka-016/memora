import 'dart:convert';
import 'dart:io';

import 'package:memora_mcp/memora_server.dart';
import 'package:memora_mcp/oauth_endpoint.dart';
import 'package:memora_mcp/firestore_dvc_data.dart';
import 'package:test/test.dart';

import '../helpers/memory_mcp_connections.dart';

void main() {
  test('Originの重複を拒否した後もMCP認証とOAuthメタデータの取得を処理する', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final client = HttpClient();
    addTearDown(() async {
      client.close(force: true);
      await server.close(force: true);
    });
    final issuer = Uri.http('127.0.0.1:${server.port}');
    final oauth = OAuthEndpoint(
      issuer: issuer,
      clients: const {'memora-mcp-chatgpt': 'https://chatgpt.com/callback'},
      googleClientId: 'google-client',
      connections: MemoryMcpConnections(),
      signingKey: List.filled(32, 15),
      exchangeGoogleCode: (_, _) async => null,
    );
    final memora = MemoraServer(
      oauth: oauth,
      loadGroups: (_) async => fail('参照権限の確認が呼ばれた'),
      loadDvcData: (_) async => fail('DVCデータの取得が呼ばれた'),
      loadCalendar: (_, _, _, _) async => fail('カレンダーの取得が呼ばれた'),
      loadTripTasks: (_, _) async => fail('旅行のタスクの取得が呼ばれた'),
      shoppingListQuery: FirestoreDvcData(
        client: client,
        runQuery: issuer,
        accessToken: () async => fail('買い物リストの取得が呼ばれた'),
      ),
    );
    server.listen(memora.handle);

    final invalid = await client.postUrl(issuer.resolve('/mcp'));
    invalid.headers
      ..noFolding('origin')
      ..add('origin', ['https://a.example', 'https://b.example']);
    final rejected = await invalid.close();
    expect(rejected.statusCode, HttpStatus.badRequest);
    await rejected.drain<void>();

    final request = await client.postUrl(issuer.resolve('/mcp'));
    final response = await request.close();
    expect(response.statusCode, 401);
    expect(
      response.headers.value('www-authenticate'),
      contains('$issuer/.well-known/oauth-protected-resource/mcp'),
    );
    await response.drain<void>();

    final metadataRequest = await client.getUrl(
      issuer.resolve('/.well-known/oauth-protected-resource/mcp'),
    );
    final metadataResponse = await metadataRequest.close();
    final metadata = jsonDecode(
      await utf8.decoder.bind(metadataResponse).join(),
    );
    expect(metadata, {
      'resource': '$issuer/mcp',
      'authorization_servers': ['$issuer'],
      'scopes_supported': ['memora:read', 'memora:readwrite'],
    });
  });
}
