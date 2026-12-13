import 'dart:convert';
import 'dart:io';

import 'package:memora_mcp/firestore_dvc_data.dart';
import 'package:test/test.dart';

void main() {
  test('Firebase UIDに対応する本人が所属する通常グループを参照できる', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final client = HttpClient();
    addTearDown(() async {
      client.close(force: true);
      await server.close(force: true);
    });

    server.listen((request) async {
      if (request.method == 'POST') {
        final body = jsonDecode(await utf8.decoder.bind(request).join());
        final query = body['structuredQuery'];
        final filter = query['where']['fieldFilter'];
        final value = filter['value']['stringValue'];
        if (query['from'].single['collectionId'] == 'members') {
          expect(filter['field']['fieldPath'], 'accountId');
          request.response.write(
            jsonEncode([
              if (value == 'user-1')
                {
                  'document': {
                    'name': 'documents/members/member-1',
                    'fields': {},
                  },
                },
            ]),
          );
        } else {
          expect(query['from'].single['collectionId'], 'group_members');
          expect(filter['field']['fieldPath'], 'memberId');
          expect(value, 'member-1');
          request.response.write(
            jsonEncode([
              for (final id in ['group-1', 'deleted-group'])
                {
                  'document': {
                    'name': 'documents/group_members/$id:member-1',
                    'fields': {
                      'groupId': {'stringValue': id},
                    },
                  },
                },
            ]),
          );
        }
      } else if (request.uri.path == '/documents/groups/group-1') {
        request.response.write(
          jsonEncode({
            'fields': {
              'name': {'stringValue': '家族'},
            },
          }),
        );
      } else {
        request.response.statusCode = 404;
      }
      await request.response.close();
    });

    final firestore = FirestoreDvcData(
      client: client,
      runQuery: Uri.http('127.0.0.1:${server.port}', '/documents:runQuery'),
      accessToken: () async => 'token',
    );
    expect(await firestore.loadGroups('user-1'), {'group-1': '家族'});
    expect(await firestore.loadGroups('unknown-user'), isEmpty);
  });
}
