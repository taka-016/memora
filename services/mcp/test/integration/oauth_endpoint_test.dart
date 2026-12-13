import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:memora_mcp/oauth_endpoint.dart';
import 'package:test/test.dart';

void main() {
  test('Google認可コードとPKCEを検証してFirebase UIDに対応するトークンを発行する', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final client = HttpClient();
    addTearDown(() async {
      client.close(force: true);
      await server.close(force: true);
    });
    final issuer = Uri.http('127.0.0.1:${server.port}');
    final redirect = Uri.https('chatgpt.com', '/callback');
    final oauth = OAuthEndpoint(
      issuer: issuer,
      clientId: 'chatgpt-client',
      clientRedirect: redirect,
      googleClientId: 'google-client',
      signingKey: List.filled(32, 15),
      exchangeGoogleCode: (code, verifier) async {
        expect(code, 'google-code');
        expect(verifier, hasLength(43));
        return 'firebase-uid';
      },
    );
    server.listen((request) async {
      await oauth.handle(request);
      await request.response.close();
    });
    Future<HttpClientResponse> get(
      String path,
      Map<String, String> query, {
      String? cookie,
    }) async {
      final request = await client.getUrl(
        issuer.resolve(path).replace(queryParameters: query),
      );
      request.followRedirects = false;
      if (cookie != null) request.headers.set('cookie', cookie);
      return request.close();
    }

    final verifier = List.filled(43, 'a').join();
    final challenge = base64UrlEncode(
      sha256.convert(ascii.encode(verifier)).bytes,
    ).replaceAll('=', '');
    final resource = issuer.resolve('/mcp').toString();
    final authorize = await get('/authorize', {
      'client_id': 'chatgpt-client',
      'redirect_uri': '$redirect',
      'resource': resource,
      'state': 'chatgpt-state',
      'response_type': 'code',
      'code_challenge': challenge,
      'code_challenge_method': 'S256',
    });
    expect(authorize.statusCode, 302);
    final google = Uri.parse(authorize.headers.value('location')!);
    final cookie = authorize.cookies.single;
    await authorize.drain<void>();
    final callback = await get('/oauth/google/callback', {
      'code': 'google-code',
      'state': google.queryParameters['state']!,
    }, cookie: '${cookie.name}=${cookie.value}');
    expect(callback.statusCode, 302);
    final reply = Uri.parse(callback.headers.value('location')!);
    expect(reply.queryParameters['state'], 'chatgpt-state');
    await callback.drain<void>();

    Future<(int, Map<String, dynamic>)> exchange(String proof) async {
      final request = await client.postUrl(issuer.resolve('/token'));
      request.headers.contentType = ContentType(
        'application',
        'x-www-form-urlencoded',
      );
      request.write(
        Uri(
          queryParameters: {
            'grant_type': 'authorization_code',
            'code': reply.queryParameters['code']!,
            'client_id': 'chatgpt-client',
            'redirect_uri': '$redirect',
            'code_verifier': proof,
            'resource': resource,
          },
        ).query,
      );
      final response = await request.close();
      return (
        response.statusCode,
        jsonDecode(await utf8.decoder.bind(response).join())
            as Map<String, dynamic>,
      );
    }

    expect((await exchange(List.filled(43, 'b').join())).$1, 400);
    final (status, token) = await exchange(verifier);
    expect(status, 200);
    expect(
      await oauth.verifyToken(token['access_token'] as String),
      'firebase-uid',
    );
    expect(await oauth.verifyToken(reply.queryParameters['code']!), isNull);
  });
}
