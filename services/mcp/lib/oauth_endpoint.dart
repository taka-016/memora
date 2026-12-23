import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';

import 'mcp_connections.dart';

class OAuthEndpoint {
  OAuthEndpoint({
    required this.issuer,
    required Map<String, String> clients,
    required this.googleClientId,
    required List<int> signingKey,
    required this.exchangeGoogleCode,
    required McpConnections connections,
  }) : _clients = Map.unmodifiable(clients),
       _connections = connections,
       _hmac = Hmac(sha256, signingKey) {
    if (signingKey.length < 32) throw ArgumentError('署名鍵は32バイト以上必要です。');
  }

  final Uri issuer;
  final Map<String, String> _clients;
  final String googleClientId;
  final Future<String?> Function(String code, String verifier)
  exchangeGoogleCode;
  final McpConnections _connections;
  final Hmac _hmac;
  final Random _random = Random.secure();

  static const _callback = '/oauth/google/callback';
  static const _cookieName = 'memora_oauth';
  static const _readScope = 'memora:read';
  static const _readWriteScope = 'memora:readwrite';
  static const _supportedScopes = [_readScope, _readWriteScope];

  static String? _normalizeScope(Object? value) => switch (value) {
    _readScope => _readScope,
    _readWriteScope => _readWriteScope,
    '$_readScope $_readWriteScope' ||
    '$_readWriteScope $_readScope' => '$_readScope $_readWriteScope',
    _ => null,
  };
  static const _accessLifetime = 600;
  static const _connectionLifetime = 365 * 24 * 60 * 60;
  static const _idleLifetime = 30 * 24 * 60 * 60;
  static const _retryWindow = 30;
  String get _resource => issuer.resolve('/mcp').toString();

  Future<String?> verifyToken(String token) async {
    final claims = _read(token, 'access');
    if (_normalizeScope(claims?['scope']) == null ||
        !_clients.containsKey(claims?['client_id']))
      return null;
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
            'scopes_supported': _supportedScopes,
          });
        case ('GET', '/.well-known/oauth-authorization-server'):
          _json(response, {
            'issuer': '$issuer',
            'authorization_endpoint': '${issuer.resolve('/authorize')}',
            'token_endpoint': '${issuer.resolve('/token')}',
            'response_types_supported': ['code'],
            'grant_types_supported': ['authorization_code', 'refresh_token'],
            'code_challenge_methods_supported': ['S256'],
            'token_endpoint_auth_methods_supported': ['none'],
            'scopes_supported': _supportedScopes,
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
    }
  }

  void _authorize(HttpRequest request) {
    final query = request.uri.queryParameters;
    final state = query['state'];
    final scope = _normalizeScope(query['scope'] ?? _readScope);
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
        scope == null) {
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
        'client_id': query['client_id'],
        'redirect_uri': query['redirect_uri'],
        'state': state,
        'scope': scope,
        'challenge': challenge,
        'nonce': nonce,
      }),
    });
    _redirect(request.response, upstream);
  }

  void _googleCallback(HttpRequest request) {
    final query = request.uri.queryParameters;
    final state = _read(query['state'], 'state');
    final redirect = _clients[state?['client_id']];
    if (state == null ||
        _normalizeScope(state['scope']) == null ||
        redirect == null ||
        redirect != state['redirect_uri'] ||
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
    final clientRedirect = Uri.parse(redirect);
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
              'client_id': state['client_id'],
              'redirect_uri': redirect,
              'code': code,
              'challenge': state['challenge'],
              'nonce': state['nonce'],
              'scope': state['scope'],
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
    if (form['grant_type'] == 'refresh_token') {
      await _refresh(response, form);
      return;
    }
    if (!_matchesClient(form) || form['grant_type'] != 'authorization_code') {
      _error(response, 'invalid_request');
      return;
    }
    final clientId = form['client_id']!;
    final code = _read(form['code'], 'code');
    final verifier = form['code_verifier'];
    final scope = _normalizeScope(code?['scope']);
    if (code == null ||
        scope == null ||
        (form['scope'] != null && _normalizeScope(form['scope']) != scope) ||
        code['client_id'] != clientId ||
        code['redirect_uri'] != form['redirect_uri'] ||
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
    final now = _now;
    final id = _randomString();
    final expires = now + _connectionLifetime;
    final refresh = _refreshToken(clientId, id, 0, expires);
    try {
      await _connections.create(id, {
        'userId': uid,
        'clientId': clientId,
        'resource': _resource,
        'scope': scope,
        'createdAt': _timestamp(now),
        'expiresAt': expires,
        'deleteAt': _timestamp(now + _idleLifetime),
        'revoked': false,
        'generation': 0,
        'refreshHash': _refreshHash(refresh),
      });
    } catch (_) {
      _storageUnavailable(response);
      return;
    }
    _tokens(response, clientId, id, uid, refresh, scope);
  }

  Future<void> _refresh(HttpResponse response, Map<String, String> form) async {
    final clientId = form['client_id'];
    final requestedScope = _normalizeScope(form['scope']);
    if (clientId == null ||
        !_clients.containsKey(clientId) ||
        (form['resource'] != null && form['resource'] != _resource) ||
        (form['scope'] != null && requestedScope == null) ||
        (form['redirect_uri'] != null &&
            form['redirect_uri'] != _clients[clientId])) {
      _error(response, 'invalid_request');
      return;
    }
    final supplied = form['refresh_token'];
    if (supplied == null || supplied.isEmpty) {
      _error(response, 'invalid_request');
      return;
    }
    final claims = _read(supplied, 'refresh');
    if (claims == null || claims['client_id'] != clientId) {
      _error(response, 'invalid_grant');
      return;
    }

    final id = claims['sid'] as String;
    final generation = claims['generation'] as int;
    final hash = _refreshHash(supplied);
    final Map<String, Object>? connection;
    try {
      connection = await _connections.update(id, (fields) {
        final now = _now;
        final expires = fields['expiresAt'] as int;
        final scope = _normalizeScope(fields['scope']);
        if (fields['revoked'] == true ||
            fields['clientId'] != clientId ||
            fields['resource'] != _resource ||
            scope == null ||
            (requestedScope != null && requestedScope != scope) ||
            expires <= now ||
            !(fields['deleteAt'] as DateTime).isAfter(_timestamp(now))) {
          return null;
        }

        final current = fields['generation'] as int;
        if (current == generation && fields['refreshHash'] == hash) {
          return {
            ...fields,
            'generation': current + 1,
            'refreshHash': _refreshHash(
              _refreshToken(clientId, id, current + 1, expires),
            ),
            'previousHash': hash,
            'rotatedAt': now,
            'deleteAt': _timestamp(min(expires, now + _idleLifetime)),
          };
        }
        if (generation == current - 1 &&
            fields['previousHash'] == hash &&
            now < (fields['rotatedAt'] as int) + _retryWindow) {
          return fields;
        }
        // 署名済みの古い世代の再提示を検知したら接続を失効する。
        if (generation < current) return {...fields, 'revoked': true};
        return null;
      });
    } catch (_) {
      _storageUnavailable(response);
      return;
    }
    if (connection == null || connection['revoked'] == true) {
      _error(response, 'invalid_grant');
      return;
    }
    _tokens(
      response,
      clientId,
      id,
      connection['userId'] as String,
      _refreshToken(
        clientId,
        id,
        connection['generation'] as int,
        connection['expiresAt'] as int,
      ),
      connection['scope'] as String,
      issuedAt: connection['rotatedAt'] as int,
    );
  }

  String _refreshToken(
    String clientId,
    String id,
    int generation,
    int expires,
  ) => _signUntil('refresh', expires, {
    'sid': id,
    'generation': generation,
    'client_id': clientId,
  });

  String _refreshHash(String token) => _mac('refresh-hash:$token');

  DateTime _timestamp(int seconds) =>
      DateTime.fromMillisecondsSinceEpoch(seconds * 1000, isUtc: true);

  void _tokens(
    HttpResponse response,
    String clientId,
    String id,
    String uid,
    String refresh,
    String scope, {
    int? issuedAt,
  }) {
    final now = _now;
    final expires = (issuedAt ?? now) + _accessLifetime;
    _json(response, {
      'access_token': _signUntil('access', expires, {
        'sid': id,
        'client_id': clientId,
        'sub': uid,
        'scope': scope,
      }),
      'refresh_token': refresh,
      'token_type': 'Bearer',
      'expires_in': max(0, expires - now),
      'scope': scope,
    });
  }

  void _storageUnavailable(HttpResponse response) {
    response.statusCode = HttpStatus.serviceUnavailable;
    _json(response, {'error': 'temporarily_unavailable'});
  }

  bool _matchesClient(Map<String, String> values) =>
      values['redirect_uri'] != null &&
      values['redirect_uri'] == _clients[values['client_id']] &&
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

  String _sign(String use, int lifetime, Map<String, Object?> claims) =>
      _signUntil(use, _now + lifetime, claims);

  String _signUntil(String use, int expires, Map<String, Object?> claims) {
    final payload = _base64(
      utf8.encode(
        jsonEncode({
          ...claims,
          'iss': '$issuer',
          'aud': _resource,
          'use': use,
          'exp': expires,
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
