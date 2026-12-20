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

    final scripts = Directory('${project.path}/scripts/cloud')
      ..createSync(recursive: true);
    File('scripts/cloud/cleanup_mcp_images.sh')
        .copySync('${scripts.path}/cleanup_mcp_images.sh');

    for (final tool in ['docker', 'gcloud']) {
      final stub = File('${bin.path}/$tool');
      stub.writeAsStringSync('''
#!/bin/bash
printf '$tool %s\\n' "\$*" >> "\$MEMORA_TEST_COMMAND_LOG"
${tool == 'gcloud' ? r'''
case "$*" in
  'run deploy '*)
    [[ ! -f fail ]] || exit 1
    echo "$9" > current ;;
  'run revisions list '*)
    image=$(cat current)
    ready() {
      printf '{"metadata":{"creationTimestamp":"%s"},"spec":{"containers":[{"image":"%s"}]},"status":{"conditions":[{"type":"Ready","status":"%s"}]}}' "$1" "$2" "$3"
    }
    echo '['
    ready 1 "${image%:*}:20260101000000-aaaaaaaaaaaaaaaa" True
    echo ,
    ready 2 "${image%:*}:20260102000000-bbbbbbbbbbbbbbbb" False
    echo ,
    if [[ -f digest ]]; then
      ready 3 "${image%:*}@sha256:$(printf '%064d' 4)" True
    else
      ready 3 "$image" True
    fi
    echo ']' ;;
  'artifacts docker tags list '*)
    printf '%s\tsha256:%064d\n' 20260101000000-aaaaaaaaaaaaaaaa 1 20260102000000-bbbbbbbbbbbbbbbb 2 20250101000000-cccccccccccccccc 3 manual 3 "$(cut -d: -f2 current)" 4 ;;
esac
''' : ''}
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
      log.readAsLinesSync().singleWhere((line) => line.contains('run deploy')),
      contains('--project test-project --region us-central1'),
    );
  });

  test('今回と直前の成功版、手動タグ付きのイメージを残し、失敗版を削除する', () {
    final result = runJust(['mcp-deploy', 'test-project']);
    expect(result.exitCode, 0, reason: result.stderr as String);
    final commands = log.readAsLinesSync();
    final deletion = commands
        .where((line) => line.contains('images delete'))
        .single;
    expect(commands.indexOf(deletion), greaterThan(1));
    expect(
      deletion,
      contains(
        'asia-northeast1-docker.pkg.dev/test-project/memora-mcp/memora-mcp@sha256:${'2'.padLeft(64, '0')}',
      ),
    );
    expect(deletion, contains('--delete-tags'));
  });

  test('Cloud Runがイメージをダイジェストで返しても削除対象を特定する', () {
    File('${project.path}/digest').createSync();
    expect(runJust(['mcp-deploy', 'test-project']).exitCode, 0);
    expect(log.readAsStringSync(), contains('images delete'));
  });

  test('Cloud Runへのデプロイ失敗時はイメージを削除しない', () {
    File('${project.path}/fail').createSync();
    expect(runJust(['mcp-deploy', 'test-project']).exitCode, isNonZero);
    expect(log.readAsStringSync(), isNot(contains('images delete')));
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
    expect(
      commands.first,
      'gcloud auth configure-docker asia-northeast1-docker.pkg.dev --quiet',
    );
    final build = commands[1];
    final deploy = commands[2];
    final image = RegExp(
      r'--tag (asia-northeast1-docker\.pkg\.dev/test-project/memora-mcp/memora-mcp:[^ ]+)',
    ).firstMatch(build)?.group(1);
    expect(image, isNotNull);
    expect(build, contains('--platform linux/amd64 --push'));
    expect(deploy, contains('run deploy memora-mcp --project test-project'));
    expect(deploy, contains('--image $image --min 0 --cpu-throttling'));
    expect(deploy, endsWith('--set-env-vars=TZ=Asia/Tokyo'));
  });
}
