import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('初回設定を保存してデプロイし、再実行時は入力済みの設定を使う', () async {
    final project = Directory.systemTemp.createTempSync('memora_mcp_setup_');
    addTearDown(() => project.deleteSync(recursive: true));
    final bin = Directory('${project.path}/bin')..createSync();
    final log = File('${project.path}/commands.log');
    File('justfile').copySync('${project.path}/justfile');
    final scripts = Directory('${project.path}/scripts/cloud')
      ..createSync(recursive: true);
    for (final script in [
      'setup_mcp.sh',
      'cleanup_mcp_images.sh',
      'common.sh',
    ]) {
      File('scripts/cloud/$script').copySync('${scripts.path}/$script');
    }

    final mcp = Directory('${project.path}/services/mcp')
      ..createSync(recursive: true);
    for (final file in ['firebase.mcp.json', 'firestore.rules']) {
      File('services/mcp/$file').copySync('${mcp.path}/$file');
    }

    final gcloud = File('${bin.path}/gcloud')
      ..writeAsStringSync(r'''
#!/bin/bash
printf 'gcloud %s\n' "$*" >> "$MEMORA_TEST_COMMAND_LOG"
case "$1 $2" in
  'run revisions') echo '[]' ;;
  'firestore databases')
    case "$3" in
      describe) [[ -f database-created ]] ;;
      create) touch database-created ;;
    esac ;;
  'auth list') echo test@example.com ;;
  'billing projects') echo True ;;
  'projects describe') echo 123456789 ;;
  'secrets versions')
    case "$*" in
      *memora-mcp-google-client-secret*) echo 2 ;;
      *memora-mcp-signing-key*) echo 3 ;;
    esac ;;
  'services api-keys')
    if [[ "$3" == get-key-string ]]; then echo firebase-api-key; fi ;;
esac
''');
    final docker = File('${bin.path}/docker')
      ..writeAsStringSync(r'''
#!/bin/bash
printf 'docker %s\n' "$*" >> "$MEMORA_TEST_COMMAND_LOG"
''');
    final firebase = File('${bin.path}/firebase')
      ..writeAsStringSync(r'''
#!/bin/bash
printf 'firebase %s\n' "$*" >> "$MEMORA_TEST_COMMAND_LOG"
[[ "$1" == deploy && "$2" == --config && -f "$3" ]]
''');
    expect(
      Process.runSync('chmod', [
        '+x',
        gcloud.path,
        docker.path,
        firebase.path,
      ]).exitCode,
      0,
    );

    Future<String> runSetup(String input, [String? projectId]) async {
      final process = await Process.start(
        'just',
        ['mcp-setup', ?projectId],
        workingDirectory: project.path,
        environment: {
          ...Platform.environment,
          'PATH': '${bin.path}:${Platform.environment['PATH']}',
          'MEMORA_TEST_COMMAND_LOG': log.path,
        },
      );
      final stdout = systemEncoding.decoder.bind(process.stdout).join();
      final stderr = systemEncoding.decoder.bind(process.stderr).join();
      process.stdin.write(input);
      await process.stdin.close();
      expect(await process.exitCode, 0, reason: await stderr);
      return stdout;
    }

    final output = await runSetup(
      'web-client.apps.googleusercontent.com\nChatGPT\nhttps://chatgpt.com/callback\nMuse\nhttps://agent.meta.ai/api/hatch/oauth/callback\n\n',
      'test-project',
    );
    final config = File(
      '${project.path}/services/mcp/cloud-run.test-project.asia-northeast1.local.yaml',
    );
    final firstConfig = config.readAsStringSync();
    expect(
      firstConfig,
      contains('MEMORA_FIREBASE_API_KEY: "firebase-api-key"'),
    );
    expect(firstConfig, contains('memora-mcp-chatgpt'));
    expect(firstConfig, contains('memora-mcp-muse'));
    expect(
      firstConfig,
      contains('https://agent.meta.ai/api/hatch/oauth/callback'),
    );
    expect(firstConfig, contains('web-client.apps.googleusercontent.com'));
    expect(
      output,
      contains(
        'https://memora-mcp-123456789.asia-northeast1.run.app/oauth/google/callback',
      ),
    );
    expect(
      log.readAsLinesSync().singleWhere((line) => line.contains('run deploy')),
      allOf(
        contains('run deploy memora-mcp'),
        contains(
          '--env-vars-file=services/mcp/cloud-run.test-project.asia-northeast1.local.yaml',
        ),
        contains('--no-invoker-iam-check'),
        contains(
          'MEMORA_GOOGLE_CLIENT_SECRET=memora-mcp-google-client-secret:2',
        ),
        contains('MEMORA_MCP_SIGNING_KEY=memora-mcp-signing-key:3'),
      ),
    );

    final commands = log.readAsStringSync();
    expect(
      commands,
      contains('firestore databases create --database=memora-mcp'),
    );
    expect(
      commands,
      contains(
        'firebase deploy --config services/mcp/firebase.mcp.json --only firestore:rules',
      ),
    );
    expect(
      commands,
      contains(
        'fields ttls update deleteAt --collection-group=mcp_connections --enable-ttl --database=memora-mcp',
      ),
    );
    expect(
      commands,
      contains(
        'roles/datastore.user --condition=expression=resource.name == "projects/test-project/databases/memora-mcp"',
      ),
    );

    log.writeAsStringSync('');
    await runSetup('\n');
    expect(config.readAsStringSync(), firstConfig);
    expect(log.readAsStringSync(), isNot(contains('get-key-string')));
    expect(log.readAsStringSync(), isNot(contains('databases create')));
    expect(
      log.readAsLinesSync().singleWhere((line) => line.contains('run deploy')),
      contains('run deploy memora-mcp'),
    );
    await runSetup('-muse\n\n');
    expect(config.readAsStringSync(), isNot(contains('memora-mcp-muse')));
    expect(config.readAsStringSync(), contains('memora-mcp-chatgpt'));
  });
}
