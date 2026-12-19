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
    for (final tool in ['gcloud', 'firebase', 'npm', 'sleep']) {
      final stub = file('bin/$tool')
        ..writeAsStringSync(r'''#!/bin/bash
echo "${0##*/} $*" >> commands
case "$*" in
  'auth list '*) echo user ;;
  'billing projects describe '*) if [[ -e paid ]]; then echo True; else echo False; fi ;;
  'billing projects link '*) if [[ ! -e blocked ]]; then touch paid; fi ;;
  'iam service-accounts describe '*) test -e account ;;
  'iam service-accounts create '*) touch account ;;
  'deploy '*) if [[ -e deploy_failed ]]; then exit 1; fi ;;
  'projects add-iam-policy-binding '*)
    if [[ -e denied ]]; then echo PERMISSION_DENIED >&2; exit 1; fi
    if [[ -e pending ]]; then
      if [[ ! -e stalled ]]; then unlink pending; fi
      echo 'INVALID_ARGUMENT: Service account memora-functions@test-project.iam.gserviceaccount.com does not exist.' >&2
      exit 1
    fi ;;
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

  test('サービスアカウントの反映後に権限付与を再試行してデプロイする', () async {
    file('pending').createSync();
    final log = await run('functions-setup');
    expect('roles/datastore.user'.allMatches(log).length, 2);
    expect(log, contains('firebase deploy'));
  });

  test('サービスアカウントが反映されない場合は再試行を打ち切る', () async {
    file('pending').createSync();
    file('stalled').createSync();
    final log = await run('functions-setup', fails: true);
    expect('roles/datastore.user'.allMatches(log).length, greaterThan(1));
    expect(log, isNot(contains('firebase deploy')));
  });

  test('権限不足なら再試行せずに停止する', () async {
    file('denied').createSync();
    final log = await run('functions-setup', fails: true);
    expect('roles/datastore.user'.allMatches(log).length, 1);
    expect(log, isNot(contains('firebase deploy')));
  });

  test('請求先の紐づけ後も課金が無効ならデプロイしない', () async {
    file('blocked').createSync();
    final log = await run('functions-setup', fails: true);
    expect(log, contains('billing projects link test-project'));
    expect(log, isNot(contains('firebase deploy')));
  });

  test('専用アカウントに配備前にイベント受信権限、配備後にFirestoreトリガー3件だけの呼び出し権限を付与する', () async {
    const member =
        'serviceAccount:memora-functions@test-project.iam.gserviceaccount.com';
    const invoke = 'gcloud functions add-invoker-policy-binding';
    final log = await run('functions-setup');
    final deploy = log.indexOf('firebase deploy');
    expect(deploy, greaterThanOrEqualTo(0));
    expect(
      log.substring(0, deploy),
      contains(
        'gcloud projects add-iam-policy-binding test-project --member $member --role roles/eventarc.eventReceiver --condition=None',
      ),
    );
    expect(log, isNot(contains('roles/run.invoker')));
    expect(log.substring(0, deploy), isNot(contains(invoke)));
    expect(
      const LineSplitter()
          .convert(log.substring(deploy))
          .where((line) => line.startsWith(invoke)),
      unorderedEquals([
        for (final name in [
          'syncGroupMembership',
          'syncMemberAccount',
          'syncDeletedGroup',
        ])
          '$invoke $name --project test-project --region asia-northeast1 --member $member',
      ]),
    );
  });

  test('配備に失敗した場合は呼び出し権限を付与しない', () async {
    file('deploy_failed').createSync();
    final log = await run('functions-setup', fails: true);
    expect(log, contains('firebase deploy'));
    expect(log, isNot(contains('functions add-invoker-policy-binding')));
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
