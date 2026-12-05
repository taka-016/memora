import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory workspace;
  late Directory defaults;
  late Directory agent;

  const files = {
    'extensions/subagent/index.ts': '拡張の入口',
    'extensions/subagent/agents.ts': 'エージェントの読み込み',
    'agents/reviewer.md': '独立レビュー',
    'agents/scout.md': '調査',
  };

  File file(Directory directory, String path) =>
      File('${directory.path}/$path');

  Future<void> runSetup({String? destination, int expectedExitCode = 0}) async {
    final result = await Process.run(
      'bash',
      [
        '${Directory.current.path}/docker/setup_pi_subagents.sh',
        defaults.path,
        destination ?? agent.path,
      ],
      workingDirectory: workspace.path,
      environment: {'HOME': workspace.path},
    );
    expect(result.exitCode, expectedExitCode, reason: '${result.stderr}');
  }

  setUp(() {
    workspace = Directory.systemTemp.createTempSync('memora pi ');
    addTearDown(() => workspace.deleteSync(recursive: true));
    defaults = Directory('${workspace.path}/defaults');
    agent = Directory('${workspace.path}/agent');
    for (final entry in files.entries) {
      file(defaults, entry.key)
        ..createSync(recursive: true)
        ..writeAsStringSync(entry.value);
    }
  });

  test('空の設定先にサブエージェントの初期ファイルを配置する', () async {
    await runSetup();

    for (final entry in files.entries) {
      expect(file(agent, entry.key).readAsStringSync(), entry.value);
    }
  });

  test('ホーム相対のPi設定先を展開して配置する', () async {
    await runSetup(destination: '~/agent');

    expect(file(agent, 'agents/reviewer.md').readAsStringSync(), '独立レビュー');
    expect(Directory('${workspace.path}/~').existsSync(), isFalse);
  });

  test('Piのパッケージが設定済みなら初期ファイルを配置しない', () async {
    file(agent, 'settings.json')
      ..createSync(recursive: true)
      ..writeAsStringSync('{"packages":["npm:pi-subagent"]}');

    await runSetup();

    expect(Directory('${agent.path}/extensions').existsSync(), isFalse);
    expect(Directory('${agent.path}/agents').existsSync(), isFalse);
  });

  test('別ファイル名で保存された既存のエージェント定義を優先する', () async {
    final custom = file(agent, 'agents/custom.md')
      ..createSync(recursive: true)
      ..writeAsStringSync('---\nname: reviewer\n---\n個人の定義');

    await runSetup();

    expect(custom.existsSync(), isTrue);
    expect(file(agent, 'agents/reviewer.md').existsSync(), isFalse);
  });

  test('ホーム相対のパスに親参照があってもPiと同じ場所に配置する', () async {
    final target = Directory('${workspace.path}/other/child')
      ..createSync(recursive: true);
    Link('${workspace.path}/current').createSync(target.path);

    await runSetup(destination: '~/current/../agent');

    expect(file(agent, 'agents/reviewer.md').readAsStringSync(), '独立レビュー');
    expect(Directory('${workspace.path}/other/agent').existsSync(), isFalse);
  });

  test('リンクと親参照を含む絶対パスもPiと同じ場所に配置する', () async {
    final target = Directory('${workspace.path}/other/child')
      ..createSync(recursive: true);
    Link('${workspace.path}/current').createSync(target.path);

    await runSetup(destination: '${workspace.path}/current/../agent');

    expect(file(agent, 'agents/reviewer.md').readAsStringSync(), '独立レビュー');
    expect(Directory('${workspace.path}/other/agent').existsSync(), isFalse);
  });

  test('モデルだけを設定したPiにも初期ファイルは追加しない', () async {
    final models = file(agent, 'models.json')
      ..createSync(recursive: true)
      ..writeAsStringSync('{}');

    await runSetup();

    expect(agent.listSync().map((entry) => entry.path), [models.path]);
  });

  test('起動ディレクトリに依存する設定先には配置しない', () async {
    await runSetup(destination: 'agent', expectedExitCode: 1);

    expect(agent.existsSync(), isFalse);
  });

  for (final path in [
    'extensions/subagent/index.js',
    'extensions/subagent.ts',
    'extensions/subagent.js',
  ]) {
    test('既存の拡張（$path）と競合する初期拡張を配置しない', () async {
      final entry = file(agent, path)
        ..createSync(recursive: true)
        ..writeAsStringSync('個人の拡張');

      await runSetup();

      expect(entry.readAsStringSync(), '個人の拡張');
      expect(file(agent, 'extensions/subagent/index.ts').existsSync(), isFalse);
      expect(file(agent, 'agents/reviewer.md').existsSync(), isFalse);
    });
  }

  test('既存の定義ディレクトリへのリンクを維持する', () async {
    final definitions = Directory('${workspace.path}/definitions')
      ..createSync();
    agent.createSync();
    final link = Link('${agent.path}/agents')..createSync(definitions.path);

    await runSetup();

    expect(link.targetSync(), definitions.path);
    expect(definitions.listSync(), isEmpty);
  });

  test('既存のエージェント定義と拡張のリンクを維持する', () async {
    final reviewer = file(agent, 'agents/reviewer.md')
      ..createSync(recursive: true)
      ..writeAsStringSync('個人の定義');
    final extension = file(agent, 'extensions/subagent/index.ts');
    extension.parent.createSync(recursive: true);
    final link = Link(extension.path)
      ..createSync(file(defaults, files.keys.first).path);
    final originalTarget = link.targetSync();

    await runSetup();
    await runSetup();

    expect(reviewer.readAsStringSync(), '個人の定義');
    expect(link.targetSync(), originalTarget);
    expect(file(agent, 'agents/scout.md').existsSync(), isFalse);
    expect(file(agent, 'extensions/subagent/agents.ts').existsSync(), isFalse);
  });
}
