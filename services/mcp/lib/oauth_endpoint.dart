import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';

class OAuthEndpoint {
  OAuthEndpoint({
    required this.issuer,
    required this.clientId,
    required this.clientRedirect,
    required this.googleClientId,
    required List<int> signingKey,
    required this.exchangeGoogleCode,
  }) : _hmac = Hmac(sha256, signingKey) {
    if (signingKey.length < 32) throw ArgumentError('署名鍵は32バイト以上必要です。');
  }

  final Uri issuer;
  final String clientId;
  final Uri clientRedirect;
  final String googleClientId;
  final Future<String?> Function(String code, String verifier)
  exchangeGoogleCode;
  final Hmac _hmac;
  final Random _random = Random.secure();

  static const _callback = '/oauth/google/callback';
  static const _cookieName = 'memora_oauth';
  static const _scope = 'dvc:read';
  String get _resource => issuer.resolve('/mcp').toString();

  Future<String?> verifyToken(String token) async {
    final claims = _read(token, 'access');
    if (claims?['scope'] != _scope) return null;
    return claims?['sub'] as String?;
  }

  Future<void> handle(HttpRequest request) async {
    final response = request.response;
    response.headers
      ..set('cache-control', 'no-store')
      ..set('referrer-policy', 'no-referrer');
    try {
      switch ((request.method, request.uri.path)) {
        case ('GET', '/.well-known/oauth-protected-resource/mcp'):
          _json(response, {
            'resource': _resource,
            'authorization_servers': ['$issuer'],
            'scopes_supported': [_scope],
          });
        case ('GET', '/.well-known/oauth-authorization-server'):
          _json(response, {
            'issuer': '$issuer',
            'authorization_endpoint': '${issuer.resolve('/authorize')}',
            'token_endpoint': '${issuer.resolve('/token')}',
            'response_types_supported': ['code'],
            'grant_types_supported': ['authorization_code'],
            'code_challenge_methods_supported': ['S256'],
            'token_endpoint_auth_methods_supported': ['none'],
            'scopes_supported': [_scope],
            'authorization_response_iss_parameter_supported': true,
          });
        case ('GET', '/authorize'):
          _authorize(request);
        case ('GET', _callback):
          _googleCallback(request);
        case ('POST', '/token'):
          await _exchange(request);
        default:
          response.statusCode = HttpStatus.notFound;
      }
    } on FormatException {
      _error(response, 'invalid_request');
    } finally {
      await response.close();
    }
  }

  void _authorize(HttpRequest request) {
    final query = request.uri.queryParameters;
    final state = query['state'];
    final challenge = query['code_challenge'];
    if (!_matchesClient(query) ||
        query['response_type'] != 'code' ||
        query['code_challenge_method'] != 'S256' ||
        challenge == null ||
        challenge.length != 43 ||
        !_pkce.hasMatch(challenge) ||
        state == null ||
        state.isEmpty ||
        state.length > 1024 ||
        (query['scope'] != null && query['scope'] != _scope)) {
      _error(request.response, 'invalid_request');
      return;
    }

    final nonce = _randomString();
    request.response.cookies.add(
      Cookie(_cookieName, nonce)
        ..path = _callback
        ..maxAge = 600
        ..secure = issuer.scheme == 'https'
        ..httpOnly = true
        ..sameSite = SameSite.lax,
    );
    final upstream = Uri.https('accounts.google.com', '/o/oauth2/v2/auth', {
      'client_id': googleClientId,
      'redirect_uri': '${issuer.resolve(_callback)}',
      'response_type': 'code',
      'scope': 'openid email',
      'code_challenge_method': 'S256',
      'code_challenge': _challenge(_googleVerifier(nonce)),
      'state': _sign('state', 600, {
        'state': state,
        'challenge': challenge,
        'nonce': nonce,
      }),
    });
    _redirect(request.response, upstream);
  }

  void _googleCallback(HttpRequest request) {
    final query = request.uri.queryParameters;
    final state = _read(query['state'], 'state');
    if (state == null ||
        !request.cookies.any(
          (cookie) =>
              cookie.name == _cookieName && cookie.value == state['nonce'],
        )) {
      _error(request.response, 'invalid_request');
      return;
    }

    request.response.cookies.add(
      Cookie(_cookieName, '')
        ..path = _callback
        ..maxAge = 0
        ..secure = issuer.scheme == 'https'
        ..httpOnly = true
        ..sameSite = SameSite.lax,
    );
    final code = query['code'];
    _redirect(
      request.response,
      clientRedirect.replace(
        queryParameters: {
          ...clientRedirect.queryParameters,
          'iss': '$issuer',
          'state': state['state'] as String,
          if (code == null)
            'error': 'access_denied'
          else
            'code': _sign('code', 120, {
              'code': code,
              'challenge': state['challenge'],
              'nonce': state['nonce'],
            }),
        },
      ),
    );
  }

  Future<void> _exchange(HttpRequest request) async {
    final response = request.response;
    if (request.headers.contentType?.mimeType !=
        'application/x-www-form-urlencoded') {
      _error(response, 'invalid_request');
      return;
    }
    final bytes = <int>[];
    await for (final chunk in request) {
      if (bytes.length + chunk.length > 16384) {
        _error(response, 'invalid_request');
        return;
      }
      bytes.addAll(chunk);
    }
    final form = Uri.splitQueryString(utf8.decode(bytes));
    if (!_matchesClient(form) || form['grant_type'] != 'authorization_code') {
      _error(response, 'invalid_request');
      return;
    }
    final code = _read(form['code'], 'code');
    final verifier = form['code_verifier'];
    if (code == null ||
        verifier == null ||
        verifier.length < 43 ||
        verifier.length > 128 ||
        !_pkce.hasMatch(verifier) ||
        _challenge(verifier) != code['challenge']) {
      _error(response, 'invalid_grant');
      return;
    }

    // Googleの認可コードは交換が一度だけ成功する。
    final String? uid;
    try {
      uid = await exchangeGoogleCode(
        code['code'] as String,
        _googleVerifier(code['nonce'] as String),
      );
    } catch (_) {
      response.statusCode = HttpStatus.badGateway;
      _json(response, {'error': 'temporarily_unavailable'});
      return;
    }
    if (uid == null || uid.isEmpty) {
      _error(response, 'invalid_grant');
      return;
    }
    const expiresIn = 3600;
    _json(response, {
      'access_token': _sign('access', expiresIn, {'sub': uid, 'scope': _scope}),
      'token_type': 'Bearer',
      'expires_in': expiresIn,
      'scope': _scope,
    });
  }

  bool _matchesClient(Map<String, String> values) =>
      values['client_id'] == clientId &&
      values['redirect_uri'] == '$clientRedirect' &&
      values['resource'] == _resource;

  static final _pkce = RegExp(r'^[A-Za-z0-9._~-]+$');

  String _randomString() =>
      _base64(List.generate(32, (_) => _random.nextInt(256)));
  String _googleVerifier(String nonce) => _mac('google:$nonce');
  String _challenge(String verifier) =>
      _base64(sha256.convert(ascii.encode(verifier)).bytes);
  String _mac(String value) => _base64(_hmac.convert(utf8.encode(value)).bytes);
  String _base64(List<int> bytes) => base64UrlEncode(bytes).replaceAll('=', '');
  int get _now => DateTime.now().millisecondsSinceEpoch ~/ 1000;

  String _sign(String use, int lifetime, Map<String, Object?> claims) {
    final payload = _base64(
      utf8.encode(
        jsonEncode({
          ...claims,
          'iss': '$issuer',
          'aud': _resource,
          'use': use,
          'exp': _now + lifetime,
        }),
      ),
    );
    return '$payload.${_mac('token:$payload')}';
  }

  Map<String, dynamic>? _read(String? token, String use) {
    final parts = token?.split('.');
    if (parts == null || parts.length != 2) return null;
    final signature = _mac('token:${parts.first}');
    final supplied = parts.last;
    if (signature.length != supplied.length) return null;
    var difference = 0;
    for (var index = 0; index < signature.length; index++) {
      difference |= signature.codeUnitAt(index) ^ supplied.codeUnitAt(index);
    }
    if (difference != 0) return null;
    try {
      final claims = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(parts.first))),
      ) as Map<String, dynamic>;
      if (claims['use'] != use ||
          claims['iss'] != '$issuer' ||
          claims['aud'] != _resource ||
          (claims['exp'] as int) <= _now) {
        return null;
      }
      return claims;
    } on FormatException {
      return null;
    }
  }

  void _error(HttpResponse response, String error) {
    response.statusCode = HttpStatus.badRequest;
    _json(response, {'error': error});
  }

  void _json(HttpResponse response, Map<String, Object> data) {
    response
      ..headers.contentType = ContentType.json
      ..write(jsonEncode(data));
  }

  void _redirect(HttpResponse response, Uri target) {
    response
      ..statusCode = HttpStatus.found
      ..headers.set(HttpHeaders.locationHeader, '$target');
  }
}
