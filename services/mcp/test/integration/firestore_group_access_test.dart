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
        expect(query['from'].single['collectionId'], 'members');
        expect(
          query['where']['fieldFilter']['field']['fieldPath'],
          'accountId',
        );
        final uid = query['where']['fieldFilter']['value']['stringValue'];
        request.response.write(
          jsonEncode([
            if (uid == 'user-1')
              {
                'document': {
                  'name': 'documents/members/member-1',
                  'fields': {},
                },
              },
          ]),
        );
      } else {
        final path = request.uri.path;
        final exists = {
          '/documents/groups/group-1',
          '/documents/groups/group-2',
          '/documents/group_members/group-1:member-1',
          '/documents/group_members/deleted-group:member-1',
        }.contains(path);
        request.response.statusCode = exists
            ? HttpStatus.ok
            : HttpStatus.notFound;
      }
      await request.response.close();
    });

    final firestore = FirestoreDvcData(
      client: client,
      runQuery: Uri.http('127.0.0.1:${server.port}', '/documents:runQuery'),
      accessToken: () async => 'token',
    );
    expect(await firestore.canReadGroup('user-1', 'group-1'), isTrue);
    expect(await firestore.canReadGroup('user-1', 'group-2'), isFalse);
    expect(await firestore.canReadGroup('user-1', 'deleted-group'), isFalse);
    expect(await firestore.canReadGroup('unknown-user', 'group-1'), isFalse);
  });
}
