import 'dart:convert';
import 'dart:io';

class FirebaseGoogleLogin {
  const FirebaseGoogleLogin({
    required this.client,
    required this.googleTokenEndpoint,
    required this.firebaseSignInEndpoint,
    required this.googleClientId,
    required this.googleClientSecret,
    required this.callback,
  });

  final HttpClient client;
  final Uri googleTokenEndpoint;
  final Uri firebaseSignInEndpoint;
  final String googleClientId;
  final String googleClientSecret;
  final Uri callback;

  Future<String?> exchange(String code, String verifier) async {
    final google = await _post(
      googleTokenEndpoint,
      ContentType('application', 'x-www-form-urlencoded'),
      Uri(
        queryParameters: {
          'code': code,
          'code_verifier': verifier,
          'client_id': googleClientId,
          'client_secret': googleClientSecret,
          'redirect_uri': '$callback',
          'grant_type': 'authorization_code',
        },
      ).query,
    );
    final googleIdToken = google?['id_token'];
    if (googleIdToken is! String || googleIdToken.isEmpty) return null;
    final firebase = await _post(
      firebaseSignInEndpoint,
      ContentType.json,
      jsonEncode({
        'requestUri': '$callback',
        'postBody': Uri(
          queryParameters: {
            'id_token': googleIdToken,
            'providerId': 'google.com',
          },
        ).query,
        'returnSecureToken': true,
      }),
    );
    if (firebase?['providerId'] != 'google.com' ||
        firebase?['emailVerified'] != true ||
        firebase?['idToken'] is! String) {
      return null;
    }
    return firebase?['localId'] as String?;
  }

  Future<Map<String, dynamic>?> _post(
    Uri uri,
    ContentType contentType,
    String body,
  ) async {
    final request = await client.postUrl(uri);
    request.followRedirects = false;
    request.headers.contentType = contentType;
    request.write(body);
    final response = await request.close();
    if (response.statusCode != HttpStatus.ok) {
      await response.drain<void>();
      return null;
    }
    return jsonDecode(await utf8.decoder.bind(response).join())
        as Map<String, dynamic>;
  }
}
