import 'dart:convert';
import 'dart:io';

import 'package:memora_mcp/calendar_events.dart';
import 'package:memora_mcp/firestore_dvc_data.dart';
import 'package:test/test.dart';

void main() {
  test('夏時間の期間に重なる予定と旅行を返し旅程の取得失敗を示す', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final client = HttpClient();
    addTearDown(() async {
      client.close(force: true);
      await server.close(force: true);
    });
    final queried = <String>[];
    server.listen((request) async {
      final body = jsonDecode(await utf8.decoder.bind(request).join());
      final query = body['structuredQuery'];
      final collection = query['from'].single['collectionId'] as String;
      queried.add(collection);
      final clauses = query['where']['compositeFilter']['filters'] as List;
      expect(clauses.first['fieldFilter']['value'], {'stringValue': 'group'});
      final filters = [
        for (final clause in clauses.skip(1))
          if (clause['fieldFilter'] case final Map filter) filter,
      ];
      if (collection == 'trip_entries') {
        expect(filters.first['value'], _text('2026-03-08'));
        expect(filters.last['value'], _text('2026-03-09'));
      } else {
        final lower = filters.first['value']['timestampValue'];
        final upper = filters.last['value']['timestampValue'];
        expect(upper, '2026-03-09T04:00:00.000Z');
        expect(
          lower,
          collection == 'calendar_events'
              ? '2026-03-08T00:00:00.000Z'
              : '2026-03-08T05:00:00.000Z',
        );
      }
      if (collection == 'itinerary_items') {
        request.response.statusCode = HttpStatus.serviceUnavailable;
        await request.response.close();
        return;
      }

      final recurring = clauses.any(
        (clause) => clause['unaryFilter']?['op'] == 'IS_NOT_NULL',
      );
      final fields = switch ((collection, recurring)) {
        ('calendar_events', true) => {
          'series': {
            ..._event('毎日の予定', '2026-03-07T14:00:00Z', '2026-03-07T15:00:00Z'),
            'recurrenceRule': _text('FREQ=DAILY;COUNT=3'),
            'timeZone': _text('America/New_York'),
            'recurrenceEndDateTime': _timestamp('2026-03-09T14:00:00Z'),
            'overrideIds': {
              'arrayValue': {
                'values': [
                  _text(
                    'series_${DateTime.utc(2026, 3, 8, 13).microsecondsSinceEpoch}',
                  ),
                ],
              },
            },
          },
        },
        ('calendar_events', false) => {
          'moved': {
            'timeZone': _text('Asia/Tokyo'),
            ..._event('移動後の予定', '2026-03-08T16:00:00Z', '2026-03-08T17:00:00Z'),
          },
          'previous': _event(
            '前日までの予定',
            '2026-03-08T04:00:00Z',
            '2026-03-08T05:00:00Z',
          ),
          'instant': _event(
            '開始時刻の予定',
            '2026-03-08T05:00:00Z',
            '2026-03-08T05:00:00Z',
          ),
          'all-day': {
            ..._event('終日の予定', '2026-03-08T00:00:00Z', '2026-03-09T00:00:00Z'),
            'isAllDay': {'booleanValue': true},
          },
        },
        _ => {
          'trip': {
            'name': _text('旅行'),
            'startDate': {'stringValue': '2026-03-07'},
            'endDate': {'stringValue': '2026-03-08'},
          },
        },
      };
      request.response.write(
        jsonEncode([
          for (final entry in fields.entries)
            {
              'document': {
                'name': 'documents/$collection/${entry.key}',
                'fields': entry.value,
              },
            },
        ]),
      );
      await request.response.close();
    });

    final data = FirestoreDvcData(
      client: client,
      runQuery: Uri.http('127.0.0.1:${server.port}', '/documents:runQuery'),
      accessToken: () async => 'test-token',
    );
    final tool = CalendarEvents(
      (_) async => {'group': '家族'},
      data.loadCalendar,
    );
    final result = (await tool.execute('user', {
      'startDate': '2026-03-08',
      'endDate': '2026-03-08',
      'timeZone': 'America/New_York',
    }))!;
    final events = (result['events'] as Map)['items'] as List;
    expect(events.map((event) => event['id']), ['all-day', 'instant', 'moved']);
    expect(events[0]['start'], '2026-03-08');
    expect(events[1]['start'], '2026-03-08T00:00:00.000-05:00');
    expect(events[2]['start'], '2026-03-08T12:00:00.000-04:00');
    final trip = ((result['trips'] as Map)['items'] as List).single;
    expect(trip['start'], '2026-03-07');
    expect(trip['end'], '2026-03-09');
    expect(trip['tripId'], 'trip');
    expect(result['itineraryItems'], {
      'status': 'error',
      'reason': 'データの取得または変換に失敗しました。',
    });
    expect(
      queried,
      unorderedEquals([
        'calendar_events',
        'calendar_events',
        'trip_entries',
        'itinerary_items',
      ]),
    );
  });
}

Map<String, Object> _text(String value) => {'stringValue': value};
Map<String, Object> _timestamp(String value) => {'timestampValue': value};

Map<String, Object> _event(String title, String start, String end) => {
  'groupId': _text('group'),
  'labelType': _text('group'),
  'title': _text(title),
  'startDateTime': _timestamp(start),
  'endDateTime': _timestamp(end),
  'isAllDay': {'booleanValue': false},
};
