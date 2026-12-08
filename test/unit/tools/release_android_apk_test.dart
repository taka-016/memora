import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _releaseScriptPath = 'scripts/app/release_android_apk.sh';
const _appModeArgumentsScriptPath = 'scripts/app/app_mode_arguments.sh';

void main() {
  late Directory testProject;

  ProcessResult runReleaseScript(List<String> arguments) {
    final environment = Map<String, String>.from(Platform.environment);
    environment['PATH'] = '${testProject.path}/bin:${environment['PATH']}';

    return Process.runSync(
      'bash',
      ['scripts/app/release_android_apk.sh', ...arguments],
      workingDirectory: testProject.path,
      environment: environment,
    );
  }

  setUp(() {
    testProject = Directory.systemTemp.createTempSync(
      'memora_release_android_apk_test_',
    );
    Directory('${testProject.path}/scripts/app').createSync(recursive: true);
    Directory('${testProject.path}/bin').createSync(recursive: true);
    File(_releaseScriptPath)
        .copySync('${testProject.path}/scripts/app/release_android_apk.sh');
    File(_appModeArgumentsScriptPath)
        .copySync('${testProject.path}/scripts/app/app_mode_arguments.sh');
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
flavor=''
previous=''
for argument in "\$@"; do
  case "\$argument" in
    --split-debug-info=*)
      symbols_dir="\${argument#*=}"
      mkdir -p "\$symbols_dir"
      cp next_apk.txt "\$symbols_dir/app.android-arm64.symbols"
      ;;
  esac
  if [ "\$previous" = '--flavor' ]; then
    flavor="\$argument"
    previous=''
    continue
  fi
  if [ "\$argument" = '--flavor' ]; then
    previous='--flavor'
  fi
done
cp next_apk.txt "build/app/outputs/flutter-apk/app-\${flavor}-release.apk"
mkdir -p "build/app/outputs/mapping/\${flavor}Release"
cp next_mapping.txt "build/app/outputs/mapping/\${flavor}Release/mapping.txt"
printf '%s\\n' "\$@" > flutter_arguments.txt
''');
    Process.runSync('chmod', ['+x', flutterStub.path]);
  });

  tearDown(() {
    testProject.deleteSync(recursive: true);
  });

  for (final mode in ['online', 'offline']) {
    test('$modeのリリース対象はARM64だけにする', () {
      final result = runReleaseScript([mode]);

      expect(result.exitCode, 0, reason: result.stderr as String);
      expect(
        File('${testProject.path}/flutter_arguments.txt').readAsLinesSync(),
        contains('--target-platform=android-arm64'),
      );
    });

    test('$modeのAPKに対応する難読化対応表とDartシンボルを再ビルド後も残す', () {
      final savedMappings = <File>[];
      final savedSymbols = <File>[];
      for (final revision in ['初回', '再ビルド']) {
        File('${testProject.path}/next_apk.txt').writeAsStringSync(revision);
        File('${testProject.path}/next_mapping.txt')
            .writeAsStringSync('$revisionの対応表');

        final result = runReleaseScript([mode]);

        expect(result.exitCode, 0, reason: result.stderr as String);
        final apk = File(
          '${testProject.path}/build/app/outputs/flutter-apk/'
          'memora-1.2.3-$mode.apk',
        );
        expect(apk.readAsStringSync(), revision);
        final digest =
            (Process.runSync('sha256sum', [apk.path]).stdout as String)
                .split(' ')
                .first;
        final mapping = File(
          '${apk.parent.path}/mappings/memora-1.2.3-$mode-$digest.mapping.txt',
        );
        expect(mapping.existsSync(), isTrue);
        expect(mapping.readAsStringSync(), '$revisionの対応表');
        expect(result.stdout, contains(mapping.path));
        savedMappings.add(mapping);
        final symbols = File(
          '${apk.parent.path}/symbols/'
          'memora-1.2.3-$mode-$digest.android-arm64.symbols',
        );
        expect(symbols.readAsStringSync(), revision);
        savedSymbols.add(symbols);
      }
      expect(savedMappings.first.readAsStringSync(), '初回の対応表');
      expect(savedMappings.last.readAsStringSync(), '再ビルドの対応表');
      expect(savedSymbols.first.readAsStringSync(), '初回');
      expect(savedSymbols.last.readAsStringSync(), '再ビルド');
    });

    test('$modeの難読化対応表がないか空なら既存APKを置き換えず失敗する', () {
      final target = File(
        '${testProject.path}/build/app/outputs/flutter-apk/'
        'memora-1.2.3-$mode.apk',
      );
      target.parent.createSync(recursive: true);
      target.writeAsStringSync('配布済みAPK');
      for (final empty in [false, true]) {
        File('${testProject.path}/bin/flutter')
            .writeAsStringSync('''#!/usr/bin/env bash
mkdir -p build/app/outputs/flutter-apk build/app/outputs/mapping/${mode}Release
printf '%s' '新しいAPK' > build/app/outputs/flutter-apk/app-$mode-release.apk
${empty ? 'touch' : 'rm -f'} build/app/outputs/mapping/${mode}Release/mapping.txt
''');

        final result = runReleaseScript([mode]);

        expect(result.exitCode, isNot(0));
        expect(result.stderr, contains('難読化対応表'));
        expect(target.readAsStringSync(), '配布済みAPK');
      }
    });

    for (final arguments in [
      ['--target-platform', 'android-x64'],
      ['--target-platform=android-arm,android-arm64'],
    ]) {
      test('$modeで対象CPUの追加指定は採番・ビルド前に拒否する（${arguments.join(' ')}）', () {
        final result = runReleaseScript([mode, ...arguments]);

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

    test('$modeの保存成功後は同じモードの過去のAPKだけを削除する', () {
      final apkDirectory = Directory(
        '${testProject.path}/build/app/outputs/flutter-apk',
      )..createSync(recursive: true);
      final otherMode = mode == 'online' ? 'offline' : 'online';
      final oldApks = ['memora-0.9.0-$mode.apk', 'memora-1.2.3-$mode.apk'];
      final retainedApks = [
        'memora-0.9.0-$otherMode.apk',
        'app-$mode-debug.apk',
        'app-$otherMode-release.apk',
        'unrelated.apk',
      ];
      for (final name in [...oldApks, ...retainedApks]) {
        File('${apkDirectory.path}/$name').writeAsStringSync(name);
      }
      final source = File('${apkDirectory.path}/app-$mode-release.apk')
        ..writeAsStringSync('新しいAPK');

      final result = runReleaseScript([mode, '--build-name', '2.0.0']);

      expect(result.exitCode, 0, reason: result.stderr as String);
      expect(
        File('${apkDirectory.path}/memora-2.0.0-$mode.apk').readAsStringSync(),
        source.readAsStringSync(),
      );
      for (final name in oldApks) {
        expect(File('${apkDirectory.path}/$name').existsSync(), isFalse);
      }
      for (final name in retainedApks) {
        expect(File('${apkDirectory.path}/$name').readAsStringSync(), name);
      }
    });
  }

  for (final failure in ['ビルド', '成果物の確認', '保存']) {
    test('$failureに失敗した場合は過去のAPKを残す', () {
      final oldApk = File(
        '${testProject.path}/build/app/outputs/flutter-apk/'
        'memora-0.9.0-offline.apk',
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

      final result = runReleaseScript(['offline']);

      expect(result.exitCode, isNot(0));
      expect(oldApk.readAsStringSync(), '過去のAPK');
    });
  }

  test('指定モードをログと成果物名で確認できる', () {
    final result = runReleaseScript(['offline']);

    expect(result.exitCode, 0, reason: result.stderr as String);
    expect(result.stdout, contains('MEMORA_APP_MODE=offline'));
    expect(
      File(
        '${testProject.path}/build/app/outputs/flutter-apk/'
        'memora-1.2.3-offline.apk',
      ).existsSync(),
      isTrue,
    );
    expect(
      File('${testProject.path}/flutter_arguments.txt').readAsStringSync(),
      allOf(
        contains('--flavor\noffline'),
        contains('--dart-define=MEMORA_APP_MODE=offline'),
      ),
    );
  });

  test('オンライン版を既存モードの成果物として生成する', () {
    final result = runReleaseScript(['online']);

    expect(result.exitCode, 0, reason: result.stderr as String);
    expect(result.stdout, contains('MEMORA_APP_MODE=online'));
    expect(
      File(
        '${testProject.path}/build/app/outputs/flutter-apk/'
        'memora-1.2.3-online.apk',
      ).existsSync(),
      isTrue,
    );
    expect(
      File('${testProject.path}/flutter_arguments.txt').readAsStringSync(),
      allOf(
        contains('--flavor\nonline'),
        contains('--dart-define=MEMORA_APP_MODE=online'),
      ),
    );
  });

  test('未指定時はオンライン版を生成する', () {
    final result = runReleaseScript([]);

    expect(result.exitCode, 0, reason: result.stderr as String);
    expect(result.stdout, contains('MEMORA_APP_MODE=online'));
    expect(
      File(
        '${testProject.path}/build/app/outputs/flutter-apk/'
        'memora-1.2.3-online.apk',
      ).existsSync(),
      isTrue,
    );
    expect(
      File('${testProject.path}/flutter_arguments.txt').readAsStringSync(),
      contains('--dart-define=MEMORA_APP_MODE=online'),
    );
  });

  for (final mode in ['auto', 'invalid']) {
    test('$modeはビルド前に設定誤りとして終了する', () {
      final result = runReleaseScript([mode]);

      expect(result.exitCode, isNot(0));
      expect(result.stderr, contains('online、offline'));
      expect(
        File('${testProject.path}/flutter_arguments.txt').existsSync(),
        isFalse,
      );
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
