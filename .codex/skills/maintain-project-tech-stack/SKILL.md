---
name: maintain-project-tech-stack
description: memoraで使用する言語・実行環境、SDK・フレームワーク、ライブラリ、ビルドツール、開発環境をまとめて調査・更新し、互換性修正・検証・PR作成まで行う。プロジェクトの技術基盤を一括更新したいときや、Flutter・パッケージ・開発環境の更新を依頼されたときに使う。
---

# プロジェクトの技術基盤の一括更新

プロジェクトの技術基盤全体を更新候補として調査し、公式の互換条件と実際の検証結果を根拠に、安全に採用できる最新構成へ進める。対象はプロジェクトの設定・導入手順で使用・管理するものとし、ユーザーによる対象指定を優先する。

- 言語・実行環境：Dart、Java、Kotlin、Node.jsなど。
- SDK・フレームワーク：Flutter、Android SDK・NDKなど。
- ライブラリ・パッケージ：直接依存・推移依存・開発依存、ネイティブライブラリ。
- ビルドツール：Gradle、AGP、Compose Compiler、コード生成ツールなど。
- 開発環境：DockerのベースOS・イメージ、npm、just、Firebase・FlutterFireなどのCLI、導入スクリプト。

## 基本方針

- 技術基盤の更新自体はtodoの確認・事前登録・完了項目整理を不要とする。上流・SDKの制約で残す更新は既存項目との重複を確認し、対象・制約元・再検討条件をtodoの「更新保留」などの独立した節に残す。ユーザーがtodo更新の省略を明示した場合は従い、残件をPRに記載する。
- 作業開始時に `coding-preparation`、アプリやテストのコード修正時に `coding` と `test-coding`、完了時に `coding-completion` を使用する。
- 現在が `main` なら `chore/` で始まる作業ブランチを作成する。
- ユーザーが対象を限定していない限り、上記の全分類を点検する。各対象について現行版・最新の正式版・採用版を確認し、更新または据え置きの理由を記録する。更新を保留する場合は再検討条件も残し、既に最新版ならその旨を記録する。
- バージョン番号だけを根拠なく揃えない。公式の互換条件を確認し、通常はその範囲内の組み合わせを採用する。ユーザー指定の最新版などで完全対応範囲を超える場合は、制約と実ビルド結果を報告し、実測での成功を公式対応と扱わない。
- JDKは最新の正式版と最新LTSを区別し、原則としてFlutter・Gradle・AGP・プラグインとの互換性を確認できる最新LTSの最新パッチ版を採用する。配布元のサポート期間も確認し、互換性のため古いLTSを選ぶ場合は理由と再検討条件を記録する。非LTSはユーザーが明示的に選択した場合に採用する。
- `dependency_overrides`、解決戦略による強制、上限の無条件撤廃で競合を隠さない。必要な場合は理由と除去条件をユーザーに示し、了承を得る。
- 推移依存の最新版未採用だけを理由に、直接依存を追加しない。
- Flutter/SDK、Dartパッケージ、Androidビルド環境、互換性修正など、独立して検証・取り消せる作業ポイントごとにコミットし、ロールバックしやすい履歴を保つ。
- 既存の未コミット差分を変更、破棄、巻き戻ししない。

## 1. 現状を記録する

次を確認し、更新前の状態を短く整理する。

```bash
git status --short --branch
flutter --version
dart --version
flutter doctor -v
flutter pub outdated
```

設定・導入手順から対象一覧を作り、Flutterやパッケージ管理コマンドに表示されない対象も含めて実際に使うバージョンを確認する。

バージョン指定箇所を `rg` で横断確認する。最低限、次を対象にする。

- `docker/Dockerfile` と関連する `docker/**/Dockerfile`
  - Ubuntu、Flutter、JDK、Android command-line tools、platform、build-tools、NDK
- `pubspec.yaml` と `pubspec.lock`
  - Dart/Flutter SDK制約、直接依存、開発依存
- `packages/**/pubspec.yaml`
  - ローカルパッケージのSDK制約と依存
- `android/settings.gradle.kts`
  - Android Gradle Plugin、built-in Kotlin、Compose Compiler、Google Services
- `android/gradle/wrapper/gradle-wrapper.properties`
  - Gradle Wrapper
- `android/app/build.gradle.kts`
  - Java、Kotlin JVM target、NDK、compileSdk、targetSdk、ネイティブ依存
- `packages/**/android/build.gradle.kts`
  - ローカルプラグインのSDK・Java・Kotlin設定
- `**/package.json` と対応するlockfile
  - JavaScriptのライブラリ、テスト・開発ツール
- `compose.yaml`、`scripts/dev/`、`justfile`、`.github/`
  - コンテナイメージ、CLIの導入・実行、CIで使用するバージョン

更新前に `just check` と、オンライン・オフライン両方のdebug APKビルドを実行する。既存の失敗やログがある場合は更新起因と混同せず、結果を記録してから進める。

```bash
flutter build apk --debug --flavor online --dart-define=MEMORA_APP_MODE=online
flutter build apk --debug --flavor offline --dart-define=MEMORA_APP_MODE=offline
```

## 2. 更新候補と互換性を調査する

情報が変化するため、毎回最新の公式資料を確認する。技術情報の検索には一次情報だけを使う。

- Flutter/Dart: Flutter公式リリースノート、移行ガイド、Dart SDK情報
- Dart/Flutterパッケージ: `flutter pub outdated`、pub.dev、公式リポジトリのchangelog・migration guide
- Android: Android DevelopersのAGPリリースノートと互換表、Gradle公式互換情報、Kotlin公式情報
- Docker開発環境: 利用しているベースイメージと各配布元の公式情報
- その他の言語・実行環境・CLI: 各配布元の正式リリース、サポート期間、互換条件

Flutter/DartパッケージのAPIや移行方法を調べる場合は、AGENTS.mdに従ってContext7でライブラリIDを解決し、公式ドキュメントを取得する。Context7に対象がない場合は公式サイトや公式リポジトリを使う。

特に次の組み合わせを一体で判断する。

- Flutter SDK ↔ Dart SDK ↔ `pubspec.yaml` のSDK制約
- Flutter SDK ↔ Android Gradle Plugin
- Android Gradle Plugin ↔ Gradle Wrapper ↔ JDK
- Android Gradle Plugin ↔ built-in Kotlin ↔ Compose Compiler
- Flutter/プラグイン ↔ compileSdk・targetSdk・minSdk・NDK
- `docker/Dockerfile` のJDK・Android SDK・NDK ↔ Androidプロジェクト設定

ビルドを実行するJDKと、Java・Kotlinの生成対象バージョンは分けて判断する。JDKを更新するだけなら生成対象を同じ番号へ上げない。既存コンテナで検証用SDK・JDKを使う場合は、各コマンドが参照する版と、再ビルド後のDocker環境が一致することを確認する。

最新版同士が非互換なら、プロジェクト全体で検証できる最も新しい互換構成を選ぶ。保留する更新は、上流の制約と再検討条件を明記する。

## 3. 技術基盤を更新する

影響源に近い順で更新する。

1. `docker/Dockerfile` のFlutter SDKを更新する。
2. Docker開発環境を再ビルドするか更新後のFlutter SDKを一時導入し、現在のシェルが参照するSDKを更新後の版へ切り替える。
3. `flutter --version` と `dart --version` を実行し、`docker/Dockerfile` で指定したFlutter版と同梱Dart版に一致することを確認する。一致しない場合は、以降のpub操作へ進まない。
4. Dart/Flutter SDK制約を、新しいFlutter同梱SDKと整合させる。
5. `flutter pub upgrade --major-versions` を使い、直接依存と開発依存の制約およびlockfileを更新する。
6. `flutter pub outdated` を再実行し、残件を確認する。
7. 必要なAndroidビルド環境を互換性マトリクスに沿って更新する。
8. Docker開発環境とAndroidプロジェクトで重複指定するNDK、JDKなどを一致させる。
9. その他の言語・実行環境、ライブラリ、CLI、ベースOS・イメージも調査結果に沿って更新する。相互に依存する対象は互換性に合わせて更新順を調整する。

一度に原因を見失わないよう、Flutter/SDK、Dartパッケージ、Androidツールの境界ごとに差分とコマンド結果を確認する。`pubspec.lock` はアプリケーションの再現可能なビルドに必要なため更新対象に含める。pubの取得・更新・追加とコード生成は逐次実行し、暗黙にpubを実行する解析・ビルドも依存更新の完了後に開始する。

`flutter pub outdated` の残件は次に分類する。

- 直接依存の制約を安全に更新できる: 更新する。
- 別の直接依存が古い推移依存を要求している: 上位パッケージの更新可否を調べる。
- Flutter/Dart SDKがバージョンを固定している: SDKの公式制約として記録する。
- 上流がまだ互換版を提供していない: 無理に解決せず、同じ制約元に従うパッケージをまとめて、対象・制約元・再検討条件をPRとtodoへ記載する。todo更新を省略する条件は「基本方針」に従う。

## 4. 破壊的変更へ対応する

コンパイル、解析、テスト、Androidビルドの失敗を一件ずつ解消する。API変更が必要なら公式の移行ガイドを根拠に、既存設計を保つ最小変更に留める。

- アプリの振る舞いを変える修正では、`coding` と `test-coding` に従って先に失敗テストを追加する。
- ビルド設定だけの互換性修正では、失敗した解析またはビルドコマンドを再現条件として扱う。
- Presentation層の依存方向など、既存アーキテクチャの制約を崩さない。
- 非推奨APIを別の非推奨APIへ置き換えない。
- 更新と無関係なリファクタリングを混ぜない。

Flutter更新後のAndroidテンプレート差分が必要なら、同じFlutter版で作成した一時プロジェクトと比較する。ただし既存のAndroid固有実装をテンプレートで上書きしない。

## 5. 検証する

変更後のFlutter版で、次を順に実行する。

```bash
flutter pub get
flutter pub outdated
just check
just check offline
flutter build apk --debug --flavor online --dart-define=MEMORA_APP_MODE=online
flutter build apk --debug --flavor offline --dart-define=MEMORA_APP_MODE=offline
just test-calendar-widget
```

- 全体テスト・Androidビルド・Dockerビルドはメモリ消費が大きいため、原則として逐次実行する。
- 重い処理の開始前に、利用可能メモリ・スワップ使用量と、Gradle・Kotlin・Dartなどの残存プロセスの数・実メモリ使用量を確認する。追加で必要なメモリの余裕を確保できない間は開始しない。
- JDK切替前に旧JDKのGradle・Kotlinデーモンを確認し、不要な待機プロセスを終了してメモリが解放されたことを確認してから、新しいJDKでの検証を開始する。
- 検証専用に起動したGradle・Kotlinデーモンは検証終了時に停止し、不要な待機プロセスを残さない。デーモンの停止では、他の作業で使用中のプロセスを停止しない。
- Gradleデーモンが消失した場合はコンパイルエラーやクラッシュ記録、OOMの有無を確認し、メモリ不足なら他の重い処理の終了とメモリの解放を確認してから単独で再実行する。

加えて次を確認する。

- 両モードの全体チェックとAndroid側の単体テストにエラー、予期しないExceptionログ、エラーログがない。
- Androidビルドが更新後のGradle Wrapper、AGP、Kotlin、JDK、SDK、NDKを実際に使用して成功する。
- Dockerが利用可能なら検証専用の明示的なタグを付けて `docker/Dockerfile` と、変更した関連Dockerfileの対象ステージをビルドする。イメージ内でFlutter・Dart・Java・javacの版と、必要なAndroid SDK・NDKの配置を、各イメージの役割に応じて確認する。
- 検証用Dockerイメージ内の確認がすべて成功したら、結果を記録した直後に `docker image rm <検証専用タグ>` でそのイメージだけを削除する。`docker image prune` や `docker system prune` など、対象を広げる削除コマンドは使わない。
- Dockerをビルドできない環境では、Dockerfileの指定値とAndroid側の整合を静的に確認し、未実施の検証を明記する。
- Flutter・Android以外の対象を更新した場合も、その対象を使う既存の導入・起動・テスト経路で互換性を確認する。
- releaseビルドはユーザーが許可し、署名情報を利用できる場合に実行する。オンラインの `just release` はFirestoreで採番するため、技術基盤の更新の検証だけを目的に自動実行しない。未実施の場合は理由とdebug APKの検証結果を報告する。

Flutterを一時SDKで検証した場合も、最終的なコマンド結果が `docker/Dockerfile` に指定した版と一致することを確認する。検証失敗を残したまま完了しない。

## 6. コミット・PR・報告を完了する

`coding-completion` とAGENTS.mdに従って、関連ファイルだけをコミットしてpushし、GitHub MCPでPRを作成する。`gh` CLIは使わない。

各作業ポイントでは、次の作業へ進む前に差分を確認し、その時点で必要な検証を通してからコミットする。各コミットは単独でrevertできる一つの関心事に限定し、互換性上不可分な変更だけを同じコミットに含める。複数の作業ポイントを最後に一括コミットしない。

PRと最終報告には次を含める。

- 調査した全対象の現行版・最新の正式版・採用版、更新・据え置きの理由と保留時の再検討条件。パッケージは管理ツールの一覧・差分を根拠にまとめてもよい
- 破壊的変更に対するコード・設定修正
- 実行した検証と結果
- `flutter pub outdated` に残るパッケージ、更新できない具体的な理由、再検討条件、todoの記録先（省略した場合はその理由）
- Dockerビルドやrelease APKなど未実施の検証と理由

更新対象がなく、既に安全な最新互換構成だった場合は、不要な差分やPRを作らず調査結果だけを報告する。
