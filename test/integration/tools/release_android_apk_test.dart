import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _releaseScriptPath = 'scripts/app/release_android_apk.sh';
const _buildArgumentsScriptPath = 'scripts/app/build_arguments.sh';

void main() {
  late Directory testProject;

  ProcessResult runReleaseScript(
    List<String> arguments, {
    String? driveDestination,
    String selection = '',
    bool failUpload = false,
  }) {
    final environment = Map<String, String>.from(Platform.environment);
    environment['PATH'] = '${testProject.path}/bin:${environment['PATH']}';
    environment.remove('MEMORA_RELEASE_DRIVE_DESTINATION');
    if (driveDestination != null) {
      environment['MEMORA_RELEASE_DRIVE_DESTINATION'] = driveDestination;
    }
    environment['XDG_CONFIG_HOME'] = '${testProject.path}/config';
    environment['MEMORA_TEST_DRIVE_INPUT'] = selection;
    File('${testProject.path}/drive_selections.txt')
        .writeAsStringSync('$selection\n');
    environment['MEMORA_TEST_UPLOAD_EXIT'] = failUpload ? '1' : '0';

    return Process.runSync(
      'bash',
      [
        '-c',
        r'exec just release "$@" <<< "$MEMORA_TEST_DRIVE_INPUT"',
        'release',
        ...arguments,
      ],
      workingDirectory: testProject.path,
      environment: environment,
      includeParentEnvironment: false,
    );
  }

  setUp(() {
    testProject = Directory.systemTemp.createTempSync(
      'memora_release_android_apk_test_',
    );
    Directory('${testProject.path}/scripts/app').createSync(recursive: true);
    Directory('${testProject.path}/bin').createSync(recursive: true);
    File('justfile').copySync('${testProject.path}/justfile');
    File(_releaseScriptPath)
        .copySync('${testProject.path}/scripts/app/release_android_apk.sh');
    File(_buildArgumentsScriptPath)
        .copySync('${testProject.path}/scripts/app/build_arguments.sh');
    File('${testProject.path}/pubspec.yaml')
        .writeAsStringSync('version: 1.2.3+4\n');
    File('${testProject.path}/next_apk.txt').writeAsStringSync('APK');
    File('${testProject.path}/next_mapping.txt').writeAsStringSync('難読化対応表');

    final dartStub = File('${testProject.path}/bin/dart');
    dartStub.writeAsStringSync(r'''#!/usr/bin/env bash
set -e
printf '%s\n' "$2" >> release_operations.txt
case "$2" in
  current) echo 16 ;;
  next)
    number=16
    if [ -f build_counter.txt ]; then number="$(cat build_counter.txt)"; fi
    number=$((number + 1))
    echo "$number" > build_counter.txt
    echo "$number"
    ;;
  require-update|maintenance) printf '%s\n' "$@" > management_arguments.txt ;;
  *) exit 1 ;;
esac
''');
    Process.runSync('chmod', ['+x', dartStub.path]);
    final flutterStub = File('${testProject.path}/bin/flutter');
    flutterStub.writeAsStringSync('''#!/usr/bin/env bash
set -e
mkdir -p build/app/outputs/flutter-apk
for argument in "\$@"; do
  case "\$argument" in
    --split-debug-info=*)
      symbols_dir="\${argument#*=}"
      mkdir -p "\$symbols_dir"
      cp next_apk.txt "\$symbols_dir/app.android-arm64.symbols"
      ;;
  esac
done
cp next_apk.txt "build/app/outputs/flutter-apk/app-release.apk"
mkdir -p "build/app/outputs/mapping/release"
cp next_mapping.txt "build/app/outputs/mapping/release/mapping.txt"
printf '%s\\n' "\$@" > flutter_arguments.txt
''');
    Process.runSync('chmod', ['+x', flutterStub.path]);
    final rcloneStub = File('${testProject.path}/bin/rclone');
    rcloneStub.writeAsStringSync(r'''#!/usr/bin/env bash
set -eu
case "$*" in
  'listremotes --long')
    printf '%s\n' '他のストレージ: local' 'drive: drive'
    exit 0
    ;;
  'lsjson --dirs-only -- drive:')
    if [[ -f drive_folders.json ]]; then
      cat drive_folders.json
    else
      printf '%s\n' '[{"Path":"Memora Releases"}]'
    fi
    exit 0
    ;;
  'lsjson --dirs-only -- drive:Memora Releases')
    printf '%s\n' '[{"Path":"家族"}]'
    exit 0
    ;;
  'lsjson --dirs-only -- drive:Memora Releases/家族')
    printf '%s\n' '[]'
    exit 0
    ;;
esac
[[ "$1" == copyto ]]
printf '%s\n' "$@" > upload_arguments.txt
cat "$2" > uploaded_apk.txt
exit "$MEMORA_TEST_UPLOAD_EXIT"
''');
    Process.runSync('chmod', ['+x', rcloneStub.path]);
    final fzfStub = File('${testProject.path}/bin/fzf');
    fzfStub.writeAsStringSync(r'''#!/usr/bin/env bash
set -eu
printf '%s\n' "$@" >> picker_arguments.txt
cat > current_picker_options.txt
cat current_picker_options.txt >> picker_options.txt
IFS= read -r selection < drive_selections.txt
sed -i '1d' drive_selections.txt
if [[ "$selection" == esc ]]; then exit 130; fi
sed -n "${selection}p" current_picker_options.txt
''');
    Process.runSync('chmod', ['+x', fzfStub.path]);
  });

  tearDown(() {
    testProject.deleteSync(recursive: true);
  });

  test('選んだ配布先を保存して次回のリリースで再利用する', () {
    final selected = runReleaseScript([
      '--drive',
      '--build-name=2.0.0',
    ], selection: '3\n4\n1');
    expect(selected.exitCode, 0, reason: selected.stderr as String);
    expect(
      File('${testProject.path}/picker_arguments.txt').readAsLinesSync(),
      contains('--layout=reverse'),
    );
    final upload = File('${testProject.path}/upload_arguments.txt');
    expect(
      upload.readAsLinesSync().last,
      'drive:Memora Releases/家族/memora-2.0.0.apk',
    );

    final next = runReleaseScript([]);
    expect(next.exitCode, 0, reason: next.stderr as String);
    expect(
      upload.readAsLinesSync().last,
      'drive:Memora Releases/家族/memora-1.2.3.apk',
    );
  });

  test('同名のフォルダを候補から外して配布先を区別できるようにする', () {
    File('${testProject.path}/drive_folders.json').writeAsStringSync(
      '[{"Path":"Memora Releases"},{"Path":"重複"},{"Path":"重複"}]',
    );
    final result = runReleaseScript(['--drive'], selection: '3\n1');

    expect(result.exitCode, 0, reason: result.stderr as String);
    expect(result.stderr, contains('同名のフォルダ'));
    expect(
      File('${testProject.path}/picker_options.txt').readAsLinesSync(),
      isNot(contains('/重複')),
    );
    expect(
      File('${testProject.path}/upload_arguments.txt').readAsLinesSync().last,
      'drive:Memora Releases/memora-1.2.3.apk',
    );
  });

  test('配布先の選択を中止したらビルドを実行しない', () {
    final result = runReleaseScript(['--drive'], selection: 'esc');

    expect(result.exitCode, isNot(0));
    expect(result.stderr, contains('中止'));
    expect(
      File('${testProject.path}/release_operations.txt').existsSync(),
      isFalse,
    );
  });

  test('設定したGoogle Driveフォルダに配布用APKだけを送る', () {
    final result = runReleaseScript(
      [],
      driveDestination: 'drive:Memora Releases/',
    );
    final apk = File(
      '${testProject.path}/build/app/outputs/flutter-apk/memora-1.2.3.apk',
    );

    expect(result.exitCode, 0, reason: result.stderr as String);
    expect(File('${testProject.path}/upload_arguments.txt').readAsLinesSync(), [
      'copyto',
      apk.path,
      'drive:Memora Releases/memora-1.2.3.apk',
    ]);
    expect(
      File('${testProject.path}/uploaded_apk.txt').readAsStringSync(),
      'APK',
    );
  });

  test('アップロードに失敗したらAPKを残して再送コマンドを表示する', () {
    final result = runReleaseScript(
      [],
      driveDestination: 'drive:',
      failUpload: true,
    );
    final apk = File(
      '${testProject.path}/build/app/outputs/flutter-apk/memora-1.2.3.apk',
    );

    expect(result.exitCode, isNot(0));
    expect(apk.readAsStringSync(), 'APK');
    expect(result.stderr, contains('rclone copyto'));
    expect(result.stderr, contains('drive:memora-1.2.3.apk'));
  });

  test('リリース対象はARM64だけにする', () {
    final result = runReleaseScript([]);

    expect(result.exitCode, 0, reason: result.stderr as String);
    expect(
      File('${testProject.path}/flutter_arguments.txt').readAsLinesSync(),
      contains('--target-platform=android-arm64'),
    );
    expect(
      File('${testProject.path}/upload_arguments.txt').existsSync(),
      isFalse,
    );
  });

  test('APKに対応する難読化対応表とDartシンボルを再ビルド後も残す', () {
    final savedMappings = <File>[];
    final savedSymbols = <File>[];
    for (final revision in ['初回', '再ビルド']) {
      File('${testProject.path}/next_apk.txt').writeAsStringSync(revision);
      File('${testProject.path}/next_mapping.txt')
          .writeAsStringSync('$revisionの対応表');

      final result = runReleaseScript([]);

      expect(result.exitCode, 0, reason: result.stderr as String);
      final apk = File(
        '${testProject.path}/build/app/outputs/flutter-apk/'
        'memora-1.2.3.apk',
      );
      expect(apk.readAsStringSync(), revision);
      final digest = (Process.runSync('sha256sum', [apk.path]).stdout as String)
          .split(' ')
          .first;
      final mapping = File(
        '${apk.parent.path}/mappings/memora-1.2.3-$digest.mapping.txt',
      );
      expect(mapping.existsSync(), isTrue);
      expect(mapping.readAsStringSync(), '$revisionの対応表');
      expect(result.stdout, contains(mapping.path));
      savedMappings.add(mapping);
      final symbols = File(
        '${apk.parent.path}/symbols/'
        'memora-1.2.3-$digest.android-arm64.symbols',
      );
      expect(symbols.readAsStringSync(), revision);
      savedSymbols.add(symbols);
    }
    expect(savedMappings.first.readAsStringSync(), '初回の対応表');
    expect(savedMappings.last.readAsStringSync(), '再ビルドの対応表');
    expect(savedSymbols.first.readAsStringSync(), '初回');
    expect(savedSymbols.last.readAsStringSync(), '再ビルド');
  });

  test('難読化対応表がないか空なら既存APKを置き換えず失敗する', () {
    final target = File(
      '${testProject.path}/build/app/outputs/flutter-apk/'
      'memora-1.2.3.apk',
    );
    target.parent.createSync(recursive: true);
    target.writeAsStringSync('配布済みAPK');
    for (final empty in [false, true]) {
      File('${testProject.path}/bin/flutter')
          .writeAsStringSync('''#!/usr/bin/env bash
mkdir -p build/app/outputs/flutter-apk build/app/outputs/mapping/release
printf '%s' '新しいAPK' > build/app/outputs/flutter-apk/app-release.apk
${empty ? 'touch' : 'rm -f'} build/app/outputs/mapping/release/mapping.txt
''');

      final result = runReleaseScript([]);

      expect(result.exitCode, isNot(0));
      expect(result.stderr, contains('難読化対応表'));
      expect(target.readAsStringSync(), '配布済みAPK');
    }
  });

  for (final arguments in [
    ['--target-platform', 'android-x64'],
    ['--target-platform=android-arm,android-arm64'],
  ]) {
    test('対象CPUの追加指定は採番・ビルド前に拒否する（${arguments.join(' ')}）', () {
      final result = runReleaseScript([...arguments]);

      expect(result.exitCode, isNot(0));
      expect(result.stderr, contains('ARM64'));
      expect(
        File('${testProject.path}/release_operations.txt').existsSync(),
        isFalse,
      );
      expect(
        File('${testProject.path}/flutter_arguments.txt').existsSync(),
        isFalse,
      );
    });
  }

  test('保存成功後は過去の配布用APKだけを削除する', () {
    final apkDirectory = Directory(
      '${testProject.path}/build/app/outputs/flutter-apk',
    )..createSync(recursive: true);
    final oldApks = ['memora-0.9.0-online.apk', 'memora-1.2.3.apk'];
    final retainedApks = [
      'app-debug.apk',
      'unrelated.apk',
      'memora-0.8.0-offline.apk',
      'memora-manual.apk',
      'memora-manual-online.apk',
    ];
    for (final name in [...oldApks, ...retainedApks]) {
      File('${apkDirectory.path}/$name').writeAsStringSync(name);
    }
    for (final name in [...oldApks, 'memora-0.8.0-offline.apk']) {
      final previous = File('${apkDirectory.path}/$name');
      final digest =
          (Process.runSync('sha256sum', [previous.path]).stdout as String)
              .split(' ')
              .first;
      final stem = name.substring(0, name.length - '.apk'.length);
      File('${apkDirectory.path}/mappings/$stem-$digest.mapping.txt')
        ..createSync(recursive: true)
        ..writeAsStringSync('過去の難読化対応表');
    }
    final source = File('${apkDirectory.path}/app-release.apk')
      ..writeAsStringSync('新しいAPK');

    final result = runReleaseScript(['--build-name', '2.0.0']);

    expect(result.exitCode, 0, reason: result.stderr as String);
    expect(
      File('${apkDirectory.path}/memora-2.0.0.apk').readAsStringSync(),
      source.readAsStringSync(),
    );
    for (final name in oldApks) {
      expect(File('${apkDirectory.path}/$name').existsSync(), isFalse);
    }
    for (final name in retainedApks) {
      expect(File('${apkDirectory.path}/$name').readAsStringSync(), name);
    }
  });
  for (final failure in ['ビルド', '成果物の確認', '保存']) {
    test('$failureに失敗した場合は過去のAPKを残す', () {
      final oldApk = File(
        '${testProject.path}/build/app/outputs/flutter-apk/'
        'memora-0.9.0.apk',
      );
      oldApk.parent.createSync(recursive: true);
      oldApk.writeAsStringSync('過去のAPK');
      switch (failure) {
        case 'ビルド':
          File('${testProject.path}/bin/flutter')
              .writeAsStringSync('#!/usr/bin/env bash\nexit 1\n');
        case '成果物の確認':
          File('${testProject.path}/bin/flutter')
              .writeAsStringSync('#!/usr/bin/env bash\nexit 0\n');
        case '保存':
          final cpStub = File('${testProject.path}/bin/cp')
            ..writeAsStringSync(r'''#!/usr/bin/env bash
if [ "$1" = '-f' ]; then exit 1; fi
exec /bin/cp "$@"
''');
          Process.runSync('chmod', ['+x', cpStub.path]);
      }

      final result = runReleaseScript([]);

      expect(result.exitCode, isNot(0));
      expect(oldApk.readAsStringSync(), '過去のAPK');
    });
  }

  test('リリースごとに採番してビルド失敗後も番号を再利用しない', () {
    final flutter = File('${testProject.path}/bin/flutter');
    final original = flutter.readAsStringSync();
    flutter.writeAsStringSync('#!/usr/bin/env bash\nexit 1\n');
    expect(runReleaseScript([]).exitCode, isNot(0));
    flutter.writeAsStringSync(original);
    expect(runReleaseScript([]).exitCode, 0);
    expect(
      File('${testProject.path}/flutter_arguments.txt').readAsLinesSync(),
      contains('--build-number=18'),
    );
    expect(
      File('${testProject.path}/release_operations.txt').readAsLinesSync(),
      ['next', 'next'],
    );
  });
}
