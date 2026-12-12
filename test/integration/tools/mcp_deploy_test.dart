import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('MCPイメージの登録後にCloud Runへデプロイする', () {
    final project = Directory.systemTemp.createTempSync('memora_mcp_deploy_');
    addTearDown(() => project.deleteSync(recursive: true));
    final bin = Directory('${project.path}/bin')..createSync();
    final log = File('${project.path}/commands.log');
    File('justfile').copySync('${project.path}/justfile');

    for (final tool in ['docker', 'gcloud']) {
      final stub = File('${bin.path}/$tool');
      stub.writeAsStringSync('''
#!/bin/bash
printf '$tool %s\\n' "\$*" >> "\$MEMORA_TEST_COMMAND_LOG"
''');
      expect(Process.runSync('chmod', ['+x', stub.path]).exitCode, 0);
    }

    final result = Process.runSync(
      'just',
      [
        'mcp-deploy',
        'test-project',
        'asia-northeast1',
        '--set-env-vars=TZ=Asia/Tokyo',
      ],
      workingDirectory: project.path,
      environment: {
        ...Platform.environment,
        'PATH': '${bin.path}:${Platform.environment['PATH']}',
        'MEMORA_TEST_COMMAND_LOG': log.path,
      },
    );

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
