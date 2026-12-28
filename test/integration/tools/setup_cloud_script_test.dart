import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _oldKey = 'AIzaOldFirebaseKey';
const _firebaseKey = 'AIzaSelectedFirebaseKey';
const _config = {
  'project_info': {'project_id': 'test-project'},
  'client': [
    {
      'client_info': {
        'mobilesdk_app_id': 'android-app',
        'android_client_info': {'package_name': 'test.memora'},
      },
      'api_key': [
        {'current_key': 'AIzaMapsKey'},
      ],
      'oauth_client': [
        {'client_type': 1, 'client_id': 'android-client'},
        {'client_type': 3, 'client_id': 'web-client'},
      ],
    },
    {
      'client_info': {'mobilesdk_app_id': 'another-app'},
      'api_key': [
        {'current_key': 'another-key'},
      ],
    },
  ],
};
const _dartConfig =
    '''class DefaultFirebaseOptions {
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: '$_oldKey',
    appId: 'android-app',
    projectId: 'test-project',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'ios-key',
    appId: 'ios-app',
    projectId: 'test-project',
  );
}
''';

void main() {
  late Directory project;
  late File commands;
  late String dartPath;
  late String justPath;

  File file(String path) => File('${project.path}/$path');

  void executable(String name, String content) {
    final script = file('bin/$name')..writeAsStringSync(content);
    Process.runSync('/bin/chmod', ['+x', script.path]);
  }

  setUp(() {
    project = Directory.systemTemp.createTempSync('memora cloud setup ');
    for (final dir in [
      'bin',
      'lib',
      'android/app',
      'scripts/firebase',
      'scripts/cloud',
    ]) {
      Directory('${project.path}/$dir').createSync(recursive: true);
    }
    File('scripts/cloud/setup.sh')
        .copySync('${project.path}/scripts/cloud/setup.sh');
    for (final name in ['set_api_key.dart']) {
      final source = File('scripts/firebase/$name');
      if (source.existsSync()) {
        source.copySync('${project.path}/scripts/firebase/$name');
      }
    }
    File('justfile').copySync('${project.path}/justfile');
    file('lib/firebase_options.dart').writeAsStringSync(_dartConfig);
    file('android/app/google-services.json')
        .writeAsStringSync(jsonEncode(_config));
    file('firebase.json').writeAsStringSync(
      jsonEncode({
        'firestore': {'rules': 'firestore.rules'},
        'flutter': {'設定': '維持する'},
      }),
    );
    file('firestore.indexes.json').writeAsStringSync('{"indexes":["既存"]}');
    commands = file('commands.log')..writeAsStringSync('');
    dartPath =
        (Process.runSync('/bin/bash', ['-c', 'command -v dart']).stdout
                as String)
            .trim();
    justPath =
        (Process.runSync('/bin/bash', ['-c', 'command -v just']).stdout
                as String)
            .trim();
    for (final name in [
      'bash',
      'dirname',
      'grep',
      'jq',
      'mv',
      'rm',
      'mktemp',
      'cat',
    ]) {
      final path =
          (Process.runSync('/bin/bash', ['-c', 'command -v $name']).stdout
                  as String)
              .trim();
      Link('${project.path}/bin/$name').createSync(path);
    }
    for (final name in [
      'firebase',
      'dart',
      'npm',
      'gcloud',
      'rclone',
      'codex',
    ]) {
      executable(name, r'''#!/bin/bash
name="${0##*/}"
printf '%s %s\n' "$name" "$*" >> "$MEMORA_TEST_COMMAND_LOG"
if [[ "$name $*" == "$MEMORA_TEST_FAIL_COMMAND" ]]; then exit 1; fi
case "$name $*" in
  'gcloud auth print-access-token')
    if [[ "$MEMORA_TEST_GCLOUD_NEEDS_LOGIN" == true && ! -f gcloud_authenticated ]]; then exit 1; fi
    echo test-access-token
    ;;
  'gcloud auth login')
    printf '%s\n' "${DISPLAY:-}" "${BROWSER:-}" > gcloud_browser_options.txt
    printf '%s' ready > gcloud_authenticated
    ;;
  'dart pub global list') echo flutterfire_cli ;;
  'dart pub global run flutterfire_cli:flutterfire configure'*)
    printf '%s' "$MEMORA_TEST_DART_CONFIG" > lib/firebase_options.dart
    printf '%s' "$MEMORA_TEST_JSON_CONFIG" > android/app/google-services.json
    ;;
  'dart scripts/firebase/set_api_key.dart') exec "$MEMORA_TEST_DART" "$@" ;;
  'firebase firestore:indexes'*) printf '%s' '{"indexes":[],"fieldOverrides":[]}' ;;
esac
''');
    }
  });

  tearDown(() => project.deleteSync(recursive: true));

  Future<ProcessResult> runSetup(
    List<String> args, {
    String input = '',
    String key = _firebaseKey,
    String failCommand = '',
    bool viaJust = false,
    String justRecipe = 'setup-cloud',
    bool gcloudNeedsLogin = false,
    bool isolatedPath = false,
  }) async {
    final process = await Process.start(
      viaJust ? justPath : '/bin/bash',
      viaJust ? [justRecipe, ...args] : ['scripts/cloud/setup.sh', ...args],
      workingDirectory: project.path,
      environment: {
        ...Platform.environment,
        'PATH': isolatedPath
            ? '${project.path}/bin'
            : '${project.path}/bin:${Platform.environment['PATH']}',
        'MEMORA_TEST_GCLOUD_NEEDS_LOGIN': '$gcloudNeedsLogin',
        'FIREBASE_API_KEY': key,
        'MEMORA_TEST_COMMAND_LOG': commands.path,
        'MEMORA_TEST_FAIL_COMMAND': failCommand,
        'MEMORA_TEST_DART': dartPath,
        'MEMORA_TEST_DART_CONFIG': _dartConfig,
        'MEMORA_TEST_JSON_CONFIG': jsonEncode(_config),
      },
    );
    final stdout = process.stdout.transform(utf8.decoder).join();
    final stderr = process.stderr.transform(utf8.decoder).join();
    process.stdin.write(input);
    await process.stdin.close();
    return ProcessResult(
      process.pid,
      await process.exitCode,
      await stdout,
      await stderr,
    );
  }

  void success(ProcessResult result) {
    expect(result.exitCode, 0, reason: '${result.stdout}\n${result.stderr}');
  }

  void expectKeyUpdated() {
    final expected = jsonDecode(jsonEncode(_config)) as Map<String, dynamic>;
    expected['client'][0]['api_key'][0]['current_key'] = _firebaseKey;
    expect(
      jsonDecode(file('android/app/google-services.json').readAsStringSync()),
      expected,
    );
    expect(
      file('lib/firebase_options.dart').readAsStringSync(),
      _dartConfig.replaceFirst(_oldKey, _firebaseKey),
    );
  }

  test('認証メニューでGoogle Driveを選ぶとrcloneの設定を開く', () async {
    success(
      await runSetup([], input: '1\n', viaJust: true, justRecipe: 'auth'),
    );
    expect(commands.readAsLinesSync(), ['rclone config']);
  });

  test('Google Cloud CLIの認証を直接指定できる', () async {
    success(await runSetup(['gcloud'], viaJust: true, justRecipe: 'auth'));
    expect(commands.readAsLinesSync(), ['gcloud auth print-access-token']);
  });

  test('Firebase CLIの認証だけを実行できる', () async {
    success(
      await runSetup(
        ['firebase'],
        viaJust: true,
        justRecipe: 'auth',
        failCommand: 'firebase projects:list',
      ),
    );
    expect(commands.readAsLinesSync(), [
      'firebase projects:list',
      'firebase login',
    ]);
  });

  test('Codex CLIのブラウザー認証を開始できる', () async {
    success(await runSetup(['codex'], viaJust: true, justRecipe: 'auth'));
    expect(commands.readAsLinesSync(), ['codex login']);
  });

  test('APIキーだけの更新はCloudへ接続せずOAuthと他アプリの設定を保つ', () async {
    success(await runSetup(['api-key']));
    expectKeyUpdated();
    expect(commands.readAsLinesSync(), [
      'dart scripts/firebase/set_api_key.dart',
    ]);
  });

  test('同じJSONのデバッグ版とリリース版へFirebase用キーを反映しDart設定を切り替える', () async {
    final config = jsonDecode(jsonEncode(_config)) as Map<String, dynamic>;
    config['client'].add({
      'client_info': {
        'mobilesdk_app_id': 'debug-app',
        'android_client_info': {'package_name': 'test.memora.debug'},
      },
      'api_key': [
        {'current_key': 'AIzaMapsKey'},
      ],
    });
    file('android/app/google-services.json')
        .writeAsStringSync(jsonEncode(config));

    success(await runSetup(['api-key']));

    final updated = jsonDecode(
      file('android/app/google-services.json').readAsStringSync(),
    );
    for (final index in [0, 2]) {
      expect(updated['client'][index]['api_key'], [
        {'current_key': _firebaseKey},
      ]);
    }
    expect(updated['client'][1], (_config['client'] as List)[1]);
    final dart = file('lib/firebase_options.dart').readAsStringSync();
    expect(dart, contains("appId: 'android-app'"));
    expect(dart, contains("appId: 'debug-app'"));
    expect(dart, contains('static const FirebaseOptions androidRelease'));
    expect(dart, contains('static const FirebaseOptions androidDebug'));
    expect(dart, contains('? androidRelease : androidDebug'));
    expect(dart, contains("bool.fromEnvironment('dart.vm.product')"));
    expect(dart, contains("bool.fromEnvironment('dart.vm.profile')"));
    expect(dart, isNot(contains(_oldKey)));
    expect(dart, contains("apiKey: 'ios-key'"));

    file('generated_options.dart').writeAsStringSync('''
class FirebaseOptions {
  final String apiKey;
  final String appId;
  final String projectId;
  const FirebaseOptions({required this.apiKey, required this.appId, required this.projectId});
}
$dart
void main() => print(DefaultFirebaseOptions.android.appId);
''');
    for (final mode in ['', 'dart.vm.product', 'dart.vm.profile']) {
      final result = await Process.run(dartPath, [
        if (mode.isNotEmpty) '-D$mode=true',
        'generated_options.dart',
      ], workingDirectory: project.path);
      success(result);
      expect(
        (result.stdout as String).trim(),
        mode.isEmpty ? 'debug-app' : 'android-app',
      );
    }

    success(await runSetup(['api-key']));
    expect(file('lib/firebase_options.dart').readAsStringSync(), dart);
  });

  test('キー未指定時は入力を受け取りキーそのものを出力しない', () async {
    final result = await runSetup(
      ['api-key'],
      key: '',
      input: '$_firebaseKey\n',
    );
    success(result);
    expectKeyUpdated();
    expect('${result.stdout}${result.stderr}', isNot(contains(_firebaseKey)));
  });

  test('設定生成では既存ファイルを更新してから指定キーへ揃えデプロイしない', () async {
    success(await runSetup(['configure']));
    expectKeyUpdated();
    expect(commands.readAsLinesSync(), [
      'firebase projects:list',
      'dart pub global list',
      'dart pub global run flutterfire_cli:flutterfire configure --platforms=android',
      'dart scripts/firebase/set_api_key.dart',
    ]);
  });

  test('引数なしではメニューからAPIキー更新だけを選択できる', () async {
    success(await runSetup([], input: '3\n'));
    expectKeyUpdated();
    expect(commands.readAsLinesSync(), [
      'dart scripts/firebase/set_api_key.dart',
    ]);
  });

  test('メニューを選択せず入力が終了した場合は処理を実行しない', () async {
    final result = await runSetup([]);
    expect(result.exitCode, isNot(0));
    expect(commands.readAsLinesSync(), isEmpty);
  });

  for (final entry in {
    'project': ['firebase use --add'],
    'rules': ['firebase deploy --only firestore:rules'],
    'indexes': ['firebase deploy --only firestore:indexes'],
    'sync-indexes': ['firebase firestore:indexes'],
  }.entries) {
    test('${entry.key}は指定したCloud処理だけを実行する', () async {
      final original = file('lib/firebase_options.dart').readAsStringSync();
      success(await runSetup([entry.key]));
      expect(commands.readAsLinesSync(), [
        'firebase projects:list',
        ...entry.value,
      ]);
      expect(file('lib/firebase_options.dart').readAsStringSync(), original);
      if (entry.key == 'indexes') {
        final config = jsonDecode(file('firebase.json').readAsStringSync());
        expect(config['firestore']['indexes'], 'firestore.indexes.json');
        expect(config['flutter'], {'設定': '維持する'});
      }
      if (entry.key == 'sync-indexes') {
        expect(jsonDecode(file('firestore.indexes.json').readAsStringSync()), {
          'indexes': [],
          'fieldOverrides': [],
        });
      }
    });
  }

  test('インデックスのデプロイでは既存のファイル指定を変更しない', () async {
    final config = {
      'firestore': {
        'rules': 'firestore.rules',
        'indexes': 'custom.indexes.json',
      },
    };
    file('firebase.json').writeAsStringSync(jsonEncode(config));

    success(await runSetup(['indexes']));

    expect(jsonDecode(file('firebase.json').readAsStringSync()), config);
  });

  test('複数処理を順に実行しログイン確認は一度だけ行う', () async {
    success(await runSetup(['rules', 'indexes']));
    expect(commands.readAsLinesSync(), [
      'firebase projects:list',
      'firebase deploy --only firestore:rules',
      'firebase deploy --only firestore:indexes',
    ]);
  });

  test('全処理ではプロジェクト選択後に設定生成・キー更新・デプロイ・取得を行う', () async {
    success(await runSetup(['all']));
    expectKeyUpdated();
    expect(commands.readAsLinesSync(), [
      'gcloud auth print-access-token',
      'firebase projects:list',
      'firebase use --add',
      'dart pub global list',
      'dart pub global run flutterfire_cli:flutterfire configure --platforms=android',
      'dart scripts/firebase/set_api_key.dart',
      'firebase deploy --only firestore:rules',
      'firebase deploy --only firestore:indexes',
      'firebase firestore:indexes',
    ]);
  });

  test('不明な処理が後ろにあっても先行する処理を実行しない', () async {
    final result = await runSetup(['rules', 'unknown']);
    expect(result.exitCode, isNot(0));
    expect(commands.readAsLinesSync(), isEmpty);
  });

  test('JSONとDartの対象アプリが違う場合は両ファイルを変更しない', () async {
    file('lib/firebase_options.dart').writeAsStringSync(
      _dartConfig.replaceFirst("'android-app'", "'wrong-app'"),
    );
    final before = file('lib/firebase_options.dart').readAsStringSync();
    final result = await runSetup(['api-key']);
    expect(result.exitCode, isNot(0));
    expect(file('lib/firebase_options.dart').readAsStringSync(), before);
    expect(
      jsonDecode(file('android/app/google-services.json').readAsStringSync()),
      _config,
    );
  });

  test('無効なキーは設定を変更する前に拒否する', () async {
    final result = await runSetup(['api-key'], key: "invalid'key");
    expect(result.exitCode, isNot(0));
    expect(file('lib/firebase_options.dart').readAsStringSync(), _dartConfig);
    expect(
      jsonDecode(file('android/app/google-services.json').readAsStringSync()),
      _config,
    );
  });

  test('インデックス取得失敗時は既存のローカルファイルを残す', () async {
    final result = await runSetup([
      'sync-indexes',
    ], failCommand: 'firebase firestore:indexes');
    expect(result.exitCode, isNot(0));
    expect(
      file('firestore.indexes.json').readAsStringSync(),
      '{"indexes":["既存"]}',
    );
  });

  test('先行処理の失敗後は次のデプロイを実行しない', () async {
    final result = await runSetup([
      'rules',
      'indexes',
    ], failCommand: 'firebase deploy --only firestore:rules');
    expect(result.exitCode, isNot(0));
    expect(commands.readAsLinesSync(), [
      'firebase projects:list',
      'firebase deploy --only firestore:rules',
    ]);
  });

  test('justから指定した処理をスクリプトへ渡せる', () async {
    success(await runSetup(['api-key'], viaJust: true));
    expectKeyUpdated();
  });
  test('Google Cloud認証だけをjustから実行し認証済みならログインとFirebase操作を省略する', () async {
    final original = file('lib/firebase_options.dart').readAsStringSync();
    final result = await runSetup(['gcloud-auth'], viaJust: true);
    success(result);
    expect(commands.readAsLinesSync(), ['gcloud auth print-access-token']);
    expect(file('lib/firebase_options.dart').readAsStringSync(), original);
    expect(
      '${result.stdout}${result.stderr}',
      isNot(contains('test-access-token')),
    );
  });

  test('未認証時はブラウザー認証を開始し取得したトークンを出力しない', () async {
    final result = await runSetup(
      ['gcloud'],
      viaJust: true,
      justRecipe: 'auth',
      gcloudNeedsLogin: true,
    );
    success(result);
    expect(commands.readAsLinesSync(), [
      'gcloud auth print-access-token',
      'gcloud auth login',
      'gcloud auth print-access-token',
    ]);
    expect(file('gcloud_browser_options.txt').readAsLinesSync(), [
      ':0',
      '/bin/true',
    ]);
    expect(
      '${result.stdout}${result.stderr}',
      isNot(contains('test-access-token')),
    );
  });

  test('メニューからGoogle Cloud認証だけを選択できる', () async {
    success(await runSetup([], input: '8\n'));
    expect(commands.readAsLinesSync(), ['gcloud auth print-access-token']);
  });

  test('Google Cloudのログイン失敗時は後続のデプロイを実行しない', () async {
    final result = await runSetup(
      ['gcloud-auth', 'rules'],
      gcloudNeedsLogin: true,
      failCommand: 'gcloud auth login',
    );
    expect(result.exitCode, isNot(0));
    expect(commands.readAsLinesSync(), [
      'gcloud auth print-access-token',
      'gcloud auth login',
    ]);
    expect(result.stdout, isNot(contains('セットアップ完了')));
  });

  test('ログイン後もトークンを取得できなければ後続のデプロイを実行しない', () async {
    final result = await runSetup([
      'gcloud-auth',
      'rules',
    ], failCommand: 'gcloud auth print-access-token');
    expect(result.exitCode, isNot(0));
    expect(commands.readAsLinesSync(), [
      'gcloud auth print-access-token',
      'gcloud auth login',
      'gcloud auth print-access-token',
    ]);
    expect(result.stdout, isNot(contains('セットアップ完了')));
  });

  test('Google Cloud CLI未導入なら全処理でインストールを案内し外部操作を始めない', () async {
    file('bin/gcloud').deleteSync();
    final result = await runSetup(['all'], isolatedPath: true);
    expect(result.exitCode, isNot(0));
    expect(result.stderr, contains('Google Cloud CLI'));
    expect(commands.readAsLinesSync(), isEmpty);
  });
}
