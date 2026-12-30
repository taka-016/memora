import 'dart:convert';
import 'dart:io';

import 'calendar_events.dart';
import 'dvc_available_points.dart';
import 'shopping_list.dart';
import 'trip_tasks.dart';

const _toolName = 'get_dvc_available_points';
const _detailsToolName = 'get_dvc_point_details';
const _protocolVersions = ['2025-11-25', '2025-06-18', '2025-03-26'];

class McpEndpoint {
  const McpEndpoint({
    required this.resource,
    required this.verifyToken,
    required this.tool,
    required this.calendar,
    required this.tripTasks,
    required this.shoppingList,
  });

  final Uri resource;
  final Future<String?> Function(String token) verifyToken;
  final DvcAvailablePoints tool;
  final CalendarEvents calendar;
  final TripTasks tripTasks;
  final ShoppingList shoppingList;

  Uri get metadata =>
      resource.resolve('/.well-known/oauth-protected-resource/mcp');

  Future<void> handle(HttpRequest request) async {
    final response = request.response;
    response.headers.set('cache-control', 'no-store');
    final origin = request.headers.value('origin');
    if (origin != null && origin != resource.origin) {
      response.statusCode = HttpStatus.forbidden;
      return;
    }

    final authorization = request.headers.value(
      HttpHeaders.authorizationHeader,
    );
    final match = RegExp(
      r'^Bearer ([^ ]+)$',
      caseSensitive: false,
    ).firstMatch(authorization ?? '');
    final uid = match == null ? null : await verifyToken(match.group(1)!);
    if (uid == null) {
      response
        ..statusCode = HttpStatus.unauthorized
        ..headers.set(
          HttpHeaders.wwwAuthenticateHeader,
          'Bearer resource_metadata="$metadata"',
        );
      return;
    }

    if (request.method != 'POST') {
      response
        ..statusCode = HttpStatus.methodNotAllowed
        ..headers.set(HttpHeaders.allowHeader, 'POST');
      return;
    }
    final version = request.headers.value('mcp-protocol-version');
    if ((version != null && !_protocolVersions.contains(version)) ||
        request.headers.contentType?.mimeType != 'application/json') {
      response.statusCode = HttpStatus.badRequest;
      return;
    }

    final bytes = <int>[];
    await for (final chunk in request) {
      if (bytes.length + chunk.length > 65536) {
        response.statusCode = HttpStatus.requestEntityTooLarge;
        return;
      }
      bytes.addAll(chunk);
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(bytes));
    } on FormatException {
      _json(response, _error(null, -32700, 'Parse error'));
      return;
    }
    if (decoded is! Map<String, dynamic> ||
        decoded['jsonrpc'] != '2.0' ||
        decoded['method'] is! String) {
      _json(response, _error(null, -32600, 'Invalid request'));
      return;
    }

    final id = decoded['id'];
    if (id == null) {
      response.statusCode = HttpStatus.accepted;
      return;
    }
    if (id is! String && id is! int) {
      _json(response, _error(null, -32600, 'Invalid request'));
      return;
    }

    final params = decoded['params'];
    if (params != null && params is! Map<String, dynamic>) {
      _json(response, _error(id, -32602, 'Invalid params'));
      return;
    }
    final arguments = params as Map<String, dynamic>? ?? {};
    final method = decoded['method'];
    final Object result;
    switch (method) {
      case 'initialize':
        final requestedVersion = arguments['protocolVersion'];
        result = {
          'protocolVersion': _protocolVersions.contains(requestedVersion)
              ? requestedVersion
              : _protocolVersions.first,
          'capabilities': {'tools': <String, Object>{}},
          'serverInfo': {'name': 'Memora', 'version': '0.1.0'},
        };
      case 'ping':
        result = <String, Object>{};
      case 'tools/list':
        result = {
          'tools': [
            CalendarEvents.schema,
            TripTasks.schema,
            ShoppingList.schema,
            {
              'name': _toolName,
              'description':
                  '対象年月のDVCポイント利用可能数を契約別に取得する。'
                  'グループ名が未指定なら年月だけで呼び出す。所属が1件なら自動選択する。'
                  'groupNamesが返ったら候補を示して利用者に確認し、選んだ名前で再度呼び出す。',
              'annotations': {'readOnlyHint': true},
              'inputSchema': {
                'type': 'object',
                'properties': {
                  'groupName': {
                    'type': 'string',
                    'description': '所属グループ名（省略可）',
                  },
                  'yearMonth': {
                    'type': 'string',
                    'description': '対象年月（YYYY-MM）',
                  },
                },
                'required': ['yearMonth'],
                'additionalProperties': false,
              },
            },
            {
              'name': _detailsToolName,
              'description':
                  'DVCポイントの利用計画向けに、契約条件、期間限定ポイント、各月の利用登録と付与元別残高を取得する。'
                  '単月の契約別残高だけを確認する場合はget_dvc_available_pointsを使う。'
                  '開始年月と終了年月は両端を含めて1〜12か月。12か月を超える場合は重複しない期間に分けて照会する。'
                  '所属が1件なら自動選択する。groupNamesが返ったら候補を示して利用者に確認し、同じ期間と選んだ名前で再度呼び出す。'
                  '各月の残高は当月までの利用を反映済みで、翌月以降の利用は未反映。'
                  '契約内で有効期限の早い順に消化し、別契約から自動補填しない。'
                  '残高が負の場合もavailablePointsを使う。sourceTypeのcontractは通常、limitedは期間限定を示す。',
              'annotations': {'readOnlyHint': true},
              'inputSchema': {
                'type': 'object',
                'properties': {
                  'groupName': {
                    'type': 'string',
                    'description': '所属グループ名（省略可）',
                  },
                  'startYearMonth': {
                    'type': 'string',
                    'description': '開始年月（YYYY-MM）',
                  },
                  'endYearMonth': {
                    'type': 'string',
                    'description': '終了年月（YYYY-MM）',
                  },
                },
                'required': ['startYearMonth', 'endYearMonth'],
                'additionalProperties': false,
              },
            },
          ],
        };
      case 'tools/call':
        final name = arguments['name'];
        final input =
            arguments['arguments'] ??
            (name == ShoppingList.name ? <String, dynamic>{} : null);
        if ((name != _toolName &&
                name != _detailsToolName &&
                name != CalendarEvents.name &&
                name != TripTasks.name &&
                name != ShoppingList.name) ||
            input is! Map<String, dynamic>) {
          _json(response, _error(id, -32602, 'Invalid tool call'));
          return;
        }
        result = await _call(uid, input, name);
      default:
        _json(response, _error(id, -32601, 'Method not found'));
        return;
    }
    _json(response, {'jsonrpc': '2.0', 'id': id, 'result': result});
  }

  Future<Map<String, Object>> _call(
    String uid,
    Map<String, dynamic> arguments,
    Object? name,
  ) async {
    try {
      final result = await switch (name) {
        CalendarEvents.name => calendar.execute(uid, arguments),
        TripTasks.name => tripTasks.execute(uid, arguments),
        ShoppingList.name => shoppingList.execute(uid, arguments),
        _detailsToolName => tool.executeDetails(uid, arguments),
        _ => tool.execute(uid, arguments),
      };
      if (result == null) return _toolError('所属グループがありません。');
      return {
        'structuredContent': result,
        'content': [
          {'type': 'text', 'text': jsonEncode(result)},
        ],
      };
    } on FormatException catch (error) {
      return _toolError(error.message);
    } catch (_) {
      final target = switch (name) {
        CalendarEvents.name => 'カレンダー',
        TripTasks.name => '旅行のタスク',
        ShoppingList.name => '買い物リスト',
        _ => 'DVCポイント',
      };
      return _toolError('${target}を取得できませんでした。時間をおいて再試行してください。');
    }
  }

  Map<String, Object> _toolError(String message) => {
    'isError': true,
    'content': [
      {'type': 'text', 'text': message},
    ],
  };

  Map<String, Object?> _error(Object? id, int code, String message) => {
    'jsonrpc': '2.0',
    'id': id,
    'error': {'code': code, 'message': message},
  };

  void _json(HttpResponse response, Object value) {
    response
      ..headers.contentType = ContentType.json
      ..write(jsonEncode(value));
  }
}
