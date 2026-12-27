import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _checkScriptPath = 'scripts/app/check.sh';

void main() {
  late Directory testProject;
  late File commandLog;

  ProcessResult runCheckScript(List<String> arguments) {
    final environment = Map<String, String>.from(Platform.environment);
    environment['PATH'] = '${testProject.path}/bin:${environment['PATH']}';
    environment['MEMORA_TEST_COMMAND_LOG'] = commandLog.path;
    environment['TMPDIR'] = '${testProject.path}/tmp';

    return Process.runSync(
      'just',
      ['check', ...arguments],
      workingDirectory: testProject.path,
      environment: environment,
    );
  }

  setUp(() {
    testProject = Directory.systemTemp.createTempSync('memora_check_test_');
    Directory('${testProject.path}/bin').createSync(recursive: true);
    Directory('${testProject.path}/tmp').createSync(recursive: true);
    Directory('${testProject.path}/scripts/app').createSync(recursive: true);
    Directory('${testProject.path}/services/mcp').createSync(recursive: true);
    File('justfile').copySync('${testProject.path}/justfile');
    File(_checkScriptPath).copySync('${testProject.path}/$_checkScriptPath');
    commandLog = File('${testProject.path}/commands.log');

    for (final command in ['dart', 'flutter']) {
      final stub = File('${testProject.path}/bin/$command');
      stub.writeAsStringSync('''#!/usr/bin/env bash
printf '$command %s\\n' "\$*" >> "\$MEMORA_TEST_COMMAND_LOG"
''');
      Process.runSync('chmod', ['+x', stub.path]);
    }
  });

  tearDown(() {
    testProject.deleteSync(recursive: true);
  });

  test('検証対象とオプションをテストコマンドへ渡す', () {
    final result = runCheckScript(['test/unit/', '--reporter', 'expanded']);

    expect(result.exitCode, 0, reason: result.stderr as String);
    expect(
      commandLog.readAsStringSync(),
      contains(
        'dart pub global run very_good_cli:very_good test test/unit/ --reporter expanded',
      ),
    );
  });
}
