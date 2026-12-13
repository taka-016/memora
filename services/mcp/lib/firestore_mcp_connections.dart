import 'dart:convert';
import 'dart:io';

import 'mcp_connections.dart';

class FirestoreMcpConnections implements McpConnections {
  FirestoreMcpConnections({
    required HttpClient client,
    required Uri documents,
    required Future<String> Function() accessToken,
  }) : _client = client,
       _documents = documents,
       _accessToken = accessToken;

  static const database = 'memora-mcp';
  static const _collection = 'mcp_connections';
  final HttpClient _client;
  final Uri _documents;
  final Future<String> Function() _accessToken;

  @override
  Future<void> create(String id, Map<String, Object> fields) async {
    final token = await _accessToken();
    if (!await _commit(id, fields, {'exists': false}, token)) {
      throw StateError('MCP接続を作成できませんでした。');
    }
  }

  @override
  Future<Map<String, Object>?> update(
    String id,
    Map<String, Object>? Function(Map<String, Object>) change,
  ) async {
    final token = await _accessToken();
    for (var attempt = 0; attempt < 5; attempt++) {
      final (status, document) = await _request('GET', _document(id), token);
      if (status == HttpStatus.notFound) return null;
      if (status != HttpStatus.ok) {
        throw StateError('MCP接続を取得できませんでした。');
      }
      final fields = (document['fields'] as Map<String, dynamic>).map(
        (name, value) => MapEntry(name, _decode(value)),
      );
      final updated = change(fields);
      if (updated == null || identical(updated, fields)) return updated;

      // 取得した版を条件にコミットし、更新や取り消しとの競合時は読み直す。
      if (await _commit(id, updated, {
        'updateTime': document['updateTime'] as String,
      }, token)) {
        return updated;
      }
    }
    throw StateError('MCP接続の更新が競合しました。');
  }

  Uri _document(String id) =>
      _documents.replace(path: '${_documents.path}/$_collection/$id');

  Future<bool> _commit(
    String id,
    Map<String, Object> fields,
    Map<String, Object> precondition,
    String token,
  ) async {
    final (status, result) = await _request(
      'POST',
      _documents.replace(path: '${_documents.path}:commit'),
      token,
      body: {
        'writes': [
          {
            'update': {
              'name': _document(id).path.substring('/v1/'.length),
              'fields': fields.map(
                (name, value) => MapEntry(name, _encode(value)),
              ),
            },
            'currentDocument': precondition,
          },
        ],
      },
    );
    if (status == HttpStatus.ok) return true;
    final error = result['error'];
    if (error is Map &&
        const {
          'ABORTED',
          'FAILED_PRECONDITION',
          'ALREADY_EXISTS',
        }.contains(error['status'])) {
      return false;
    }
    throw StateError('MCP接続を保存できませんでした。');
  }

  Future<(int, Map<String, dynamic>)> _request(
    String method,
    Uri uri,
    String token, {
    Map<String, Object>? body,
  }) async {
    final request = await _client.openUrl(method, uri);
    request.followRedirects = false;
    request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
    if (body != null) {
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode(body));
    }
    final response = await request.close();
    final result = jsonDecode(await utf8.decoder.bind(response).join());
    return (response.statusCode, result as Map<String, dynamic>);
  }

  static Map<String, Object> _encode(Object value) => switch (value) {
    String() => {'stringValue': value},
    bool() => {'booleanValue': value},
    int() => {'integerValue': '$value'},
    DateTime() => {'timestampValue': value.toUtc().toIso8601String()},
    _ => throw StateError('未対応のMCP接続の値です。'),
  };

  static Object _decode(Map<String, dynamic> value) {
    return switch (value.entries.single) {
      MapEntry(key: 'stringValue', value: final String text) => text,
      MapEntry(key: 'booleanValue', value: final bool flag) => flag,
      MapEntry(key: 'integerValue', value: final String number) => int.parse(
        number,
      ),
      MapEntry(key: 'timestampValue', value: final String timestamp) =>
        DateTime.parse(timestamp),
      _ => throw StateError('未対応のMCP接続の値です。'),
    };
  }
}
