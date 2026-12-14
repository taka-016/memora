import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory root;
  File file(String path) => File('${root.path}/$path');

  setUp(() {
    root = Directory.systemTemp.createTempSync('functions setup ');
    addTearDown(() => root.deleteSync(recursive: true));
    File('justfile').copySync(file('justfile').path);
    Directory(file('scripts/cloud').path).createSync(recursive: true);
    for (final script in Directory(
      'scripts/cloud',
    ).listSync().whereType<File>()) {
      script.copySync(file(script.path).path);
    }
    Directory(file('services/functions').path).createSync(recursive: true);
    Directory(file('bin').path).createSync();
    for (final tool in ['gcloud', 'firebase', 'npm']) {
      final stub = file('bin/$tool')
        ..writeAsStringSync(r'''#!/bin/bash
echo "${0##*/} $*" >> commands
case "$*" in
  'auth list '*) echo user ;;
  'billing projects describe '*) if [[ -e paid ]]; then echo True; else echo False; fi ;;
  'billing projects link '*) if [[ ! -e blocked ]]; then touch paid; fi ;;
  'iam service-accounts describe '*) test -e account ;;
  'iam service-accounts create '*) touch account ;;
esac
''');
      expect(Process.runSync('chmod', ['+x', stub.path]).exitCode, 0);
    }
  });

  Future<String> run(String task, {bool fails = false}) async {
    file('commands').writeAsStringSync('');
    final p = await Process.start(
      'just',
      [task, 'test-project'],
      workingDirectory: root.path,
      environment: {'PATH': '${root.path}/bin:${Platform.environment['PATH']}'},
    );
    final error = p.stderr.transform(utf8.decoder).join();
    p.stdin.writeln('billing-id');
    await p.stdin.close();
    expect(await p.exitCode, fails ? isNonZero : 0, reason: await error);
    return file('commands').readAsStringSync();
  }

  test('請求先の紐づけ後も課金が無効ならデプロイしない', () async {
    file('blocked').createSync();
    final log = await run('functions-setup', fails: true);
    expect(log, contains('billing projects link test-project'));
    expect(log, isNot(contains('firebase deploy')));
  });

  test('MCPなしで専用アカウントを準備し、再設定と単独デプロイができる', () async {
    file('firebase.json')
        .writeAsStringSync('{"firestore":{"rules":"firestore.rules"}}');
    final log = await run('functions-setup');
    for (final api in [
      'cloudfunctions',
      'cloudbuild',
      'run',
      'artifactregistry',
      'eventarc',
    ]) {
      expect(log, contains('$api.googleapis.com'));
    }
    expect(log, contains('iam service-accounts create memora-functions'));
    expect(log, contains('roles/firebaseauth.admin'));
    expect(log, contains('roles/datastore.user'));
    expect(log, isNot(contains('memora-mcp')));
    final config = jsonDecode(file('firebase.json').readAsStringSync());
    expect(config['firestore']['rules'], 'firestore.rules');
    expect(config['functions']['source'], 'services/functions');
    final again = await run('functions-setup');
    expect(again, isNot(contains('billing projects link')));
    expect(again, isNot(contains('service-accounts create')));
    final deploy = await run('functions-deploy');
    expect(deploy, isNot(contains('gcloud')));
    for (final commands in [log, again, deploy]) {
      expect(
        commands,
        contains('firebase deploy --only functions --project test-project'),
      );
      expect(
        commands,
        contains('functions:artifacts:setpolicy --location asia-northeast1'),
      );
    }
  });
}
