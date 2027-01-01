import 'dart:convert';
import 'dart:io';

import 'package:memora_mcp/firestore_dvc_data.dart';
import 'package:memora_mcp/shopping_list.dart';
import 'package:memora_mcp/trip_tasks.dart';
import 'package:test/test.dart';

void main() {
  late FirestoreDvcData firestore;
  late List<String> queries;

  setUp(() async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final client = HttpClient();
    addTearDown(() async {
      client.close(force: true);
      await server.close(force: true);
    });

    queries = [];
    server.listen((request) async {
      Object result;
      if (request.method == 'GET') {
        final trip = request.uri.pathSegments.last;
        queries.add(trip);
        result = {
          'fields': {'groupId': _text(trip == 'trip' ? 'family' : 'private')},
        };
      } else {
        final body = jsonDecode(await utf8.decoder.bind(request).join());
        final query = body['structuredQuery'];
        final collection = query['from'].single['collectionId'] as String;
        queries.add(collection);
        if (collection == 'tasks') {
          final filters = query['where']['compositeFilter']['filters'] as List;
          expect(
            {
              for (final clause in filters)
                clause['fieldFilter']['field']['fieldPath']:
                    clause['fieldFilter']['value']['stringValue'],
            },
            {'tripId': 'trip', 'groupId': 'family'},
          );
          expect(query['orderBy'].single, {
            'field': {'fieldPath': 'orderIndex'},
            'direction': 'ASCENDING',
          });
          result = [
            _row('tasks', 'task', {
              'name': _text('ホテルを予約する'),
              'tripId': _text('trip'),
              'orderIndex': {'integerValue': '0'},
              'isCompleted': {'booleanValue': true},
              'dueDate': {'timestampValue': '2027-01-03T15:00:00Z'},
            }),
          ];
        } else {
          expect(collection, 'shopping_list_items');
          if (query['where']['compositeFilter'] == null) {
            request.response.statusCode = HttpStatus.badRequest;
            await request.response.close();
            return;
          }
          final filters = query['where']['compositeFilter']['filters'] as List;
          expect(filters.first['fieldFilter']['value'], _text('family'));
          if (filters.last['fieldFilter'] case final Map listed) {
            expect(listed['field']['fieldPath'], 'isListed');
            expect(listed['value'], {'booleanValue': true});
            result = [
              _shoppingRow('茶', '1袋', true, '2026-01-03'),
              _shoppingRow('牛乳', '1本', true, null),
            ];
          } else {
            expect(filters.last['unaryFilter'], {
              'field': {'fieldPath': 'purchasedAt'},
              'op': 'IS_NOT_NULL',
            });
            expect(query['limit'], 31);
            if (query['startAt'] case final Map cursor) {
              expect(cursor['before'], isFalse);
              expect(cursor['values'].first, {
                'timestampValue': '2026-01-02T00:00:00.000Z',
              });
              expect(
                cursor['values'].last['referenceValue'],
                startsWith(
                  'projects/project/databases/(default)/documents/shopping_list_items/',
                ),
              );
              result = [_shoppingRow('米', '2袋', false, '2026-01-02')];
            } else {
              result = [
                _shoppingRow('茶', '1袋', true, '2026-01-03'),
                for (var i = 1; i <= 29; i++)
                  _shoppingRow('品物$i', '', false, '2026-01-02'),
                _shoppingRow('米', '2袋', false, '2026-01-02'),
              ];
            }
          }
        }
      }
      request.response.write(jsonEncode(result));
      await request.response.close();
    });

    firestore = FirestoreDvcData(
      client: client,
      runQuery: Uri.http(
        '127.0.0.1:${server.port}',
        '/v1/projects/project/databases/(default)/documents:runQuery',
      ),
      accessToken: () async => 'token',
    );
  });

  test('所属グループの旅行のタスクと完了状態を返す', () async {
    final tool = TripTasks(
      (_) async => {'family': '家族'},
      firestore.loadTripTasks,
    );
    final result = await tool.execute('user', {'tripId': 'trip'});
    expect(result?['tasks'], [containsPair('name', 'ホテルを予約する')]);
    expect((result?['tasks'] as List).single['isCompleted'], isTrue);
    expect(queries, ['trip', 'tasks']);
  });

  test('日本時間1月4日の締切を前日のUTC時刻で返す', () async {
    final tool = TripTasks(
      (_) async => {'family': '家族'},
      firestore.loadTripTasks,
    );
    final result = await tool.execute('user', {'tripId': 'trip'});
    final dueDate = (result?['tasks'] as List).single['dueDate'] as String;
    expect(dueDate, '2027-01-03T15:00:00.000Z');
    expect(DateTime.parse(dueDate).add(const Duration(hours: 9)).day, 4);
  });

  test('所属グループ外の旅行のタスクを取得しない', () async {
    final tool = TripTasks(
      (_) async => {'family': '家族'},
      firestore.loadTripTasks,
    );
    await expectLater(
      tool.execute('user', {'tripId': 'private-trip'}),
      throwsFormatException,
    );
    expect(queries, ['private-trip']);
  });

  test('再追加した品物を買い物リストと購入済み履歴の両方に含める', () async {
    final tool = ShoppingList((_) async => {'family': '家族'}, firestore);
    final result = await tool.execute('user', {});
    expect(result?['items'], [
      {
        'id': '牛乳',
        'name': '牛乳',
        'quantity': '1本',
        'createAt': '2026-01-01T00:00:00.000Z',
        'updateAt': null,
        'purchasedAt': null,
        'firstPurchasedAt': null,
        'purchaseCount': 0,
      },
      {
        'id': '茶',
        'name': '茶',
        'quantity': '1袋',
        'createAt': '2026-01-01T00:00:00.000Z',
        'updateAt': '2026-01-03T00:00:00.000Z',
        'purchasedAt': '2026-01-03T00:00:00.000Z',
        'firstPurchasedAt': '2026-01-01T00:00:00.000Z',
        'purchaseCount': 2,
      },
    ]);
    final history = result?['history'] as List;
    expect(history, hasLength(30));
    expect(history[1]['purchaseCount'], 1);
    expect(history[1]['firstPurchasedAt'], isNull);
    expect(history.first, {
      'id': '茶',
      'name': '茶',
      'createAt': '2026-01-01T00:00:00.000Z',
      'updateAt': '2026-01-03T00:00:00.000Z',
      'purchaseCount': 2,
      'purchasedAt': '2026-01-03T00:00:00.000Z',
      'firstPurchasedAt': '2026-01-01T00:00:00.000Z',
    });
    final cursor = result?['nextHistoryCursor'];
    expect(cursor, isA<String>());
    final next = await tool.execute('user', {'historyCursor': cursor});
    expect(next?['history'], [
      {
        'id': '米',
        'name': '米',
        'createAt': '2026-01-01T00:00:00.000Z',
        'updateAt': '2026-01-02T00:00:00.000Z',
        'purchasedAt': '2026-01-02T00:00:00.000Z',
        'firstPurchasedAt': '2026-01-02T00:00:00.000Z',
        'purchaseCount': 1,
      },
    ]);
    expect(next?['nextHistoryCursor'], isNull);
  });

  test('所属が複数ある場合は照会先を確認する', () async {
    final tool = ShoppingList(
      (_) async => {'family': '家族', 'friends': '友人'},
      firestore,
    );
    final result = await tool.execute('user', {});
    expect(result?['groupNames'], ['家族', '友人']);
    expect(
      result?['message'],
      'どのグループを照会しますか？候補を示して利用者に確認し、選んだグループ名で再度照会してください。',
    );
    expect(queries, isEmpty);
  });
}

Map<String, String> _text(String value) => {'stringValue': value};

Map<String, Object> _row(
  String collection,
  String id,
  Map<String, Object> fields,
) => {
  'document': {'name': 'documents/$collection/$id', 'fields': fields},
};

Map<String, Object> _shoppingRow(
  String name,
  String quantity,
  bool listed,
  String? date,
) => _row('shopping_list_items', name, {
  'id': _text(name),
  'groupId': _text('family'),
  'name': _text(name),
  'quantity': _text(quantity),
  'isListed': {'booleanValue': listed},
  'version': {'integerValue': '1'},
  'purchasedAt': date == null
      ? {'nullValue': null}
      : {'timestampValue': '${date}T00:00:00Z'},
  'createdAt': {'timestampValue': '2026-01-01T00:00:00Z'},
  if (name == '茶')
    'firstPurchasedAt': {'timestampValue': '2026-01-01T00:00:00Z'},
  if (name == '茶') 'purchaseCount': {'integerValue': '2'},
  if (name == '米') 'purchaseCount': {'integerValue': '1'},
  if (date != null) 'updatedAt': {'timestampValue': '${date}T00:00:00Z'},
});
