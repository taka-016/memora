import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory project;
  late File log;
  setUp(() {
    project = Directory.systemTemp.createTempSync('memora_mcp_deploy_');
    addTearDown(() => project.deleteSync(recursive: true));
    final bin = Directory('${project.path}/bin')..createSync();
    log = File('${project.path}/commands.log');
    File('justfile').copySync('${project.path}/justfile');

    for (final tool in ['docker', 'gcloud']) {
      final stub = File('${bin.path}/$tool');
      stub.writeAsStringSync('''
#!/bin/bash
printf '$tool %s\\n' "\$*" >> "\$MEMORA_TEST_COMMAND_LOG"
''');
      expect(Process.runSync('chmod', ['+x', stub.path]).exitCode, 0);
    }
  });

  ProcessResult runJust(List<String> args) {
    return Process.runSync(
      'just',
      args,
      workingDirectory: project.path,
      environment: {
        ...Platform.environment,
        'PATH': '${project.path}/bin:${Platform.environment['PATH']}',
        'MEMORA_TEST_COMMAND_LOG': log.path,
      },
    );
  }

  void addConfig(String region) {
    File(
      '${project.path}/services/mcp/cloud-run.test-project.$region.local.yaml',
    ).createSync(recursive: true);
  }

  test('引数なしで保存済みのプロジェクトと東京以外のリージョンにデプロイする', () {
    addConfig('us-central1');
    final result = runJust(['mcp-deploy']);
    expect(result.exitCode, 0, reason: result.stderr as String);
    expect(
      log.readAsLinesSync().last,
      contains('--project test-project --region us-central1'),
    );
  });

  for (final command in ['mcp-setup', 'mcp-deploy']) {
    test('$command は設定がない場合と複数ある場合に引数なしで処理を開始しない', () {
      expect(runJust([command]).stderr, contains('初回'));
      addConfig('us-central1');
      addConfig('asia-northeast1');
      expect(runJust([command]).stderr, contains('複数'));
      expect(log.existsSync(), isFalse);
    });
  }

  test('設定が複数でも指定したMCPイメージの登録後にCloud Runへデプロイする', () {
    addConfig('us-central1');
    addConfig('asia-northeast1');
    final result = runJust([
      'mcp-deploy',
      'test-project',
      'asia-northeast1',
      '--set-env-vars=TZ=Asia/Tokyo',
    ]);
    expect(result.exitCode, 0, reason: result.stderr as String);
    final commands = log.readAsLinesSync();
    expect(commands, hasLength(2));
    final image = RegExp(
      r'--tag (asia-northeast1-docker\.pkg\.dev/test-project/memora-mcp/memora-mcp:[^ ]+)',
    ).firstMatch(commands.first)?.group(1);
    expect(image, isNotNull);
    expect(commands.first, contains('--platform linux/amd64 --push'));
    expect(
      commands.last,
      contains('run deploy memora-mcp --project test-project'),
    );
    expect(commands.last, contains('--image $image --min 0 --cpu-throttling'));
    expect(commands.last, endsWith('--set-env-vars=TZ=Asia/Tokyo'));
  });
}
