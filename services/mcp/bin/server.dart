import 'dart:convert';
import 'dart:io';

import 'package:memora_mcp/firebase_google_login.dart';
import 'package:memora_mcp/firestore_dvc_data.dart';
import 'package:memora_mcp/firestore_mcp_connections.dart';
import 'package:memora_mcp/memora_server.dart';
import 'package:memora_mcp/oauth_endpoint.dart';

Future<void> main() async {
  final env = Platform.environment;
  final port = int.parse(env['PORT'] ?? '8080');
  final address = InternetAddress(
    env['MEMORA_MCP_BIND_ADDRESS'] ?? '127.0.0.1',
  );
  final issuer = Uri.parse(
    env['MEMORA_MCP_ISSUER'] ?? 'http://127.0.0.1:$port',
  );
  if (!issuer.hasAuthority ||
      issuer.userInfo.isNotEmpty ||
      issuer.path.isNotEmpty ||
      issuer.hasQuery ||
      issuer.hasFragment ||
      (issuer.scheme != 'https' &&
          !(issuer.scheme == 'http' && issuer.host == '127.0.0.1'))) {
    throw ArgumentError('MEMORA_MCP_ISSUERにはHTTPSのオリジンを指定してください。');
  }

  final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
  final googleClientId = _required('MEMORA_GOOGLE_CLIENT_ID');
  final login = FirebaseGoogleLogin(
    client: client,
    googleTokenEndpoint: Uri.https('oauth2.googleapis.com', '/token'),
    firebaseSignInEndpoint: Uri.https(
      'identitytoolkit.googleapis.com',
      '/v1/accounts:signInWithIdp',
      {'key': _required('MEMORA_FIREBASE_API_KEY')},
    ),
    googleClientId: googleClientId,
    googleClientSecret: _required('MEMORA_GOOGLE_CLIENT_SECRET'),
    callback: issuer.resolve('/oauth/google/callback'),
  );
  final projectId = _required('MEMORA_FIREBASE_PROJECT_ID');
  Future<String> accessToken() => _cloudRunAccessToken(client);
  final oauth = OAuthEndpoint(
    connections: FirestoreMcpConnections(
      client: client,
      documents: Uri.https(
        'firestore.googleapis.com',
        '/v1/projects/$projectId/databases/${FirestoreMcpConnections.database}/documents',
      ),
      accessToken: accessToken,
    ),
    issuer: issuer,
    clients: _clients(_required('MEMORA_MCP_CLIENTS')),
    googleClientId: googleClientId,
    signingKey: base64Decode(_required('MEMORA_MCP_SIGNING_KEY')),
    exchangeGoogleCode: login.exchange,
  );
  final firestore = FirestoreDvcData(
    client: client,
    runQuery: Uri.https(
      'firestore.googleapis.com',
      '/v1/projects/$projectId/databases/(default)/documents:runQuery',
    ),
    accessToken: accessToken,
  );
  final memora = MemoraServer(
    oauth: oauth,
    loadGroups: firestore.loadGroups,
    loadDvcData: firestore.load,
    loadCalendar: firestore.loadCalendar,
    loadTripTasks: firestore.loadTripTasks,
    loadShoppingList: firestore.loadShoppingList,
  );

  final server = await HttpServer.bind(address, port);
  server.listen(memora.handle);
  stdout.writeln('Memora MCPを ${address.address}:${server.port} で起動しました。');
}

String _required(String name) {
  final value = Platform.environment[name];
  if (value == null || value.isEmpty) {
    throw ArgumentError('$name を設定してください。');
  }
  return value;
}

Future<String> _cloudRunAccessToken(HttpClient client) async {
  final request = await client.getUrl(
    Uri.http(
      'metadata.google.internal',
      '/computeMetadata/v1/instance/service-accounts/default/token',
    ),
  );
  request.followRedirects = false;
  request.headers.set('Metadata-Flavor', 'Google');
  final response = await request.close();
  if (response.statusCode != HttpStatus.ok) {
    await response.drain<void>();
    throw StateError('Cloud Runのサービスアカウントを確認できませんでした。');
  }
  final token = jsonDecode(await utf8.decoder.bind(response).join());
  return token['access_token'] as String;
}

Map<String, String> _clients(String json) {
  final clients = <String, String>{};
  for (final entry in jsonDecode(json) as List) {
    final id = entry['clientId'] as String;
    final redirect = entry['redirectUri'] as String;
    final uri = Uri.parse(redirect);
    if (!RegExp(r'^memora-mcp-[a-z0-9][a-z0-9-]*$').hasMatch(id) ||
        clients.containsKey(id) ||
        uri.scheme != 'https' ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasFragment) {
      throw const FormatException('MCPのクライアントIDまたはリダイレクトURIが不正です。');
    }
    clients[id] = redirect;
  }
  if (clients.isEmpty) throw const FormatException('MCPのクライアントを登録してください。');
  return clients;
}
