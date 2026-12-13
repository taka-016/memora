import 'dart:convert';
import 'dart:io';

import 'package:memora_mcp/firebase_google_login.dart';
import 'package:test/test.dart';

void main() {
  test('Googleの認可コードをFirebaseの確認済みUIDに交換する', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final client = HttpClient();
    addTearDown(() async {
      client.close(force: true);
      await server.close(force: true);
    });
    final base = Uri.http('127.0.0.1:${server.port}');
    var verified = true;
    server.listen((request) async {
      final body = await utf8.decoder.bind(request).join();
      if (request.uri.path == '/token') {
        expect(Uri.splitQueryString(body), {
          'code': 'google-code',
          'code_verifier': 'pkce',
          'client_id': 'web-client',
          'client_secret': 'web-secret',
          'redirect_uri': '${base.resolve('/callback')}',
          'grant_type': 'authorization_code',
        });
        request.response.write(jsonEncode({'id_token': 'google-id-token'}));
      } else {
        expect(
          jsonDecode(body)['postBody'],
          'id_token=google-id-token&providerId=google.com',
        );
        request.response.write(
          jsonEncode({
            'providerId': 'google.com',
            'emailVerified': verified,
            'localId': 'firebase-uid',
            'idToken': 'firebase-id-token',
          }),
        );
      }
      await request.response.close();
    });
    final login = FirebaseGoogleLogin(
      client: client,
      googleTokenEndpoint: base.resolve('/token'),
      firebaseSignInEndpoint: base.resolve('/accounts:signInWithIdp'),
      googleClientId: 'web-client',
      googleClientSecret: 'web-secret',
      callback: base.resolve('/callback'),
    );

    expect(await login.exchange('google-code', 'pkce'), 'firebase-uid');
    verified = false;
    expect(await login.exchange('google-code', 'pkce'), isNull);
  });
}
