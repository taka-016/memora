import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:memora_mcp/oauth_endpoint.dart';
import 'package:test/test.dart';

import '../helpers/memory_mcp_connections.dart';

void main() {
  const clients = {
    'memora-mcp-chatgpt': 'https://chatgpt.com/callback',
    'memora-mcp-muse': 'https://agent.meta.ai/api/hatch/oauth/callback',
  };
  for (final (id, requestedScope, scope) in [
    (clients.keys.first, null, 'memora:read'),
    (clients.keys.last, 'memora:readwrite', 'memora:readwrite'),
    (
      clients.keys.first,
      'memora:read memora:readwrite',
      'memora:read memora:readwrite',
    ),
    (
      clients.keys.first,
      'memora:readwrite memora:read',
      'memora:read memora:readwrite',
    ),
  ]) {
    final other = clients.keys.singleWhere((key) => key != id);
    test(
      '$id ($requestedScope) のGoogle認可コードとPKCEを検証してFirebase UIDに対応するトークンを発行する',
      () async {
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        final client = HttpClient();
        addTearDown(() async {
          client.close(force: true);
          await server.close(force: true);
        });
        final issuer = Uri.http('127.0.0.1:${server.port}');
        final redirect = clients[id]!;
        final oauth = OAuthEndpoint(
          issuer: issuer,
          clients: clients,
          googleClientId: 'google-client',
          connections: MemoryMcpConnections(),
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
        final query = {
          'client_id': id,
          'redirect_uri': '$redirect',
          'resource': resource,
          'state': '$id-state',
          'scope': ?requestedScope,
          'response_type': 'code',
          'code_challenge': challenge,
          'code_challenge_method': 'S256',
        };
        final mismatch = await get('/authorize', {
          ...query,
          'client_id': other,
        });
        expect(mismatch.statusCode, 400);
        await mismatch.drain<void>();
        final authorize = await get('/authorize', query);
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
        expect(reply.toString().split('?').first, redirect);
        expect(reply.queryParameters['state'], '$id-state');
        await callback.drain<void>();

        Future<(int, Map<String, dynamic>)> exchange(
          String proof,
          String clientId,
        ) async {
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
                'client_id': clientId,
                'redirect_uri': clients[clientId],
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

        expect((await exchange(List.filled(43, 'b').join(), id)).$1, 400);
        expect((await exchange(verifier, other)).$1, 400);
        final (status, token) = await exchange(verifier, id);
        expect(status, 200);
        expect(token['expires_in'], 600);
        expect(token['scope'], scope);
        final refresh = token['refresh_token'] as String;
        expect(refresh, isNotEmpty);

        Future<(int, Map<String, dynamic>)> renew(
          String token, {
          String? clientId,
          String? target,
          String? requestedScope,
        }) async {
          final request = await client.postUrl(issuer.resolve('/token'));
          request.headers.contentType = ContentType(
            'application',
            'x-www-form-urlencoded',
          );
          request.write(
            Uri(
              queryParameters: {
                'grant_type': 'refresh_token',
                'refresh_token': token,
                'client_id': clientId ?? id,
                'resource': target ?? resource,
                'scope': requestedScope ?? scope,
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

        expect((await renew(refresh, clientId: other)).$1, 400);
        expect((await renew(refresh, target: '$resource/other')).$1, 400);
        expect((await renew(refresh, requestedScope: 'dvc:write')).$1, 400);

        if (scope == 'memora:read') {
          expect(
            (await renew(
              refresh,
              requestedScope: 'memora:read memora:readwrite',
            )).$1,
            400,
          );
        }
        expect((await renew(refresh, requestedScope: 'dvc:read')).$1, 400);

        final results = await Future.wait([renew(refresh), renew(refresh)]);
        expect(results.map((result) => result.$1), everyElement(200));
        final successor = results.first.$2['refresh_token'] as String;
        expect(successor, isNot(refresh));
        expect(results.first.$2['scope'], scope);
        expect(results.last.$2['refresh_token'], successor);
        final renewedAccess = await oauth.verifyToken(
          results.first.$2['access_token'] as String,
        );
        expect(renewedAccess, 'firebase-uid');
        final next = await renew(successor);
        expect(next.$1, 200);
        expect((await renew(refresh)).$2['error'], 'invalid_grant');
        expect(
          (await renew(next.$2['refresh_token'] as String)).$2['error'],
          'invalid_grant',
        );
        final access = await oauth.verifyToken(token['access_token'] as String);
        expect(access, 'firebase-uid');
        expect(await oauth.verifyToken(reply.queryParameters['code']!), isNull);
      },
    );
  }
}
