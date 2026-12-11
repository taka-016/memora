# ToDo List

## dotからMemoraの予定とDVCポイントを確認する

ChatGPTのdotで家族の予定を確認し、次の旅行の宿泊月にどのDVCポイント契約から何ポイント使えるか把握できるようにする。[カレンダーとDVCポイントのユーザーストーリー](./user_stories.md)に沿い、初期範囲はオンライン版の予定・旅行・旅程とDVCポイントの読み取り連携とする。dotはMCP経由で問い合わせ時点のFirestoreデータを参照する。Googleカレンダー同期、スプレッドシートへの出力、年表の照会、MCP経由の書き込みは初期範囲外。

### 完成時のフォルダ構成

```text
memora/
├── apps/
│   └── memora/
│       ├── lib/
│       │   ├── main.dart
│       │   ├── presentation/
│       │   ├── composition_root/
│       │   └── infrastructure/  # Flutterアプリ固有
│       ├── android/
│       ├── assets/
│       └── pubspec.yaml
├── services/
│   └── mcp/
│       ├── lib/
│       ├── Dockerfile
│       ├── pubspec.yaml
│       └── README.md
└── packages/
    ├── memora_core/
    │   ├── lib/
    │   │   ├── domain/
    │   │   ├── application/
    │   │   └── infrastructure/  # 共通
    │   └── pubspec.yaml
    ├── memora_android_widget_toast/
    └── memora_repository_guard_generator/
```

主要ディレクトリのみを示す。現在のFlutterアプリはリポジトリ直下にあり、移行時に `lib/core/` の各ファイルも責務に応じて配置する。

### 実装順

- `services/mcp/` に、架空の予定を返すDartのMCPサーバーを置く。ChatGPT Plusの個人ワークスペースでカスタムMCPを追加できることは確認済み。Cloud RunのStreamable HTTP対応HTTPSエンドポイントを登録し、Androidのdotとの会話および定期実行から、このサーバーのツールを呼び出せるか確認して結果を記録する。実データへの接続は会話での呼び出しを確認してから進める。
  - Cloud Runは請求先アカウントを設定し、リクエストベース課金で最小インスタンス数を0にする。個人利用を想定し、無料枠とFirestoreの読み取り・Artifact Registryのイメージ保管・外向き通信の費用を確認する。[Cloud Runの料金](https://cloud.google.com/run/pricing)
  - 初めてMCPサーバーを運用する人向けに、`services/mcp/README.md` に手順をまとめる。必要なツールとGoogle Cloudの初期設定、DartのHTTPサーバーのローカル起動・動作確認、コンテナイメージのビルドとArtifact Registryへの登録、Cloud Runへの初回デプロイ・更新、HTTPSエンドポイントの登録とdotからの確認までを、実際に使うコマンドと確認結果が分かる形で記載する。定型コマンドはjustfileにまとめて参照する。
- 接続検証とは別の変更で、同一リポジトリを次の3区分に整理する。各ディレクトリに `pubspec.yaml` を置き、アプリとMCPは `memora_core` を参照して個別にビルド・デプロイできるようにする。アプリ移動に合わせてjustfile・CI・生成コード・アセットの参照先を更新する。AndroidのアプリID・署名設定、オンライン版とオフライン版の組み立て、既存のアプリ動作を維持する。アプリでは共通処理を従来どおり同一プロセス内で実行する。
  - `apps/memora/` にFlutterアプリの起動処理、`presentation/`、`composition_root/`、端末カレンダー・通知・ウィジェット・SQLiteなどアプリ固有の実装を置く。
  - `services/mcp/` にMCPの起動処理、ツール定義、認証・認可、依存の組み立てとCloud Run用のコンテナ定義を置く。
  - `packages/memora_core/` に `domain/` と `application/` をまとめ、Firestoreのクエリやデータ変換など両方で使える具象実装を `infrastructure/` に置く。Firestoreへの接続や認証のうち実行環境に依存する処理は、それぞれの実行先で組み立てる。
- 同じCloud RunサービスにChatGPTとのOAuth認可を追加し、既存のFirebase AuthenticationのGoogleログインでMemoraの利用者を確認する。検証したFirebase UIDにMCP用アクセストークンを対応付け、ツール呼び出しごとにトークンと対象グループの参照権限を確認する。Firebase・Cloud Run・ChatGPTで必要な認証設定と接続確認の手順をMCPのREADMEに追記する。[MCPの認証仕様](https://developers.openai.com/plugins/build/auth)
- 指定期間に重なる予定・旅行・旅程をFirestoreから読み取り、種別・件名・日時など予定確認に必要な項目を返す。繰り返し予定の展開、個別回の変更、旅行・旅程の変換はアプリと共用し、同じ期間を問い合わせたときにアプリと同じ予定が確認できるようにする。
- 指定したグループ・年月のDVCポイント利用可能数を契約別に返す。契約・利用履歴・期間限定ポイントを取得し、既存のDVCポイント計算をアプリとMCPで共用する。アプリ画面と計算結果が一致し、dotが旅行の日程と宿泊月の照会を組み合わせて回答できるようにする。

## 外部プラグインのbuilt-in Kotlin対応版への更新

- KGP未対応の外部プラグイン（home_widget、workmanager_android）がbuilt-in Kotlin対応版に更新されたら対応する

## 依存パッケージの更新保留（上流・SDKの対応待ち）

[PR #600](https://github.com/taka-016/memora/pull/600)で更新できなかった9件を、以下の条件で再検討する。互換性のある組み合わせが解決できたら対象の依存制約と`pubspec.lock`を更新し、解消した項目を削除する。

- `build`・`build_runner`・`build_config`・`built_collection`：Mockitoが`build <5`の制約を解消したら、`build 5`を要求する新しい`build_runner`と、それに制約される生成用パッケージをまとめて更新する。
- `cross_file`：`file_picker`・`share_plus`とそれらの実装パッケージが0.4系以降に対応したら更新する。
- `dbus`・`gsettings`：`geolocator_linux`・`geoclue`が`dbus`の0.7系制約を解消したら、0.8系を要求する`gsettings`とまとめて更新する。
- `material_color_utilities`・`test_api`：Flutter・`flutter_test`が固定するバージョンが進んだら、Flutter SDKの更新に合わせて更新する。

---

## 検討保留（実装タスクとは別枠・方針未決定）

この節は、実装できる粒度に達していない検討事項と調査結果の保管先とする。既存の実装タスクとは区別し、ユーザーが方針を決めるまで実装に着手しない。

### Firestoreの読み取り削減の追加候補（優先度5以降）

年表・旅行は現在少量だが、全履歴取得と広範囲の再取得を続けると蓄積に比例して読み取りが増える。以下は対応未決定の検討事項とする。

- **5. 年表の全年取得・広範囲の再取得**: グループと各メンバーのメモは全年分、旅行は初期状態で前後5年の計11年分を問い合わせる。復帰時の1分間隔の抑制を超えた更新や旅行保存時のProvider全体の無効化で再取得が増える。表示・追加表示する期間への限定と、変更したメンバー・グループ・年だけの更新を検討する。
- **6. グループID取得のための全メンバー取得**: 通知の所属ID取得でも画面用の全メンバー付きグループ取得を使う。認可文書のIDだけを取得する経路と、画面間の取得済みデータの共有を検討する。
- **8. 旅行保存時の全子データ取得・再作成**: タイトルだけの変更でも全場所・全タスク・全旅程を取得し、削除・再作成する。基本情報と子データの変更の分離を、既存の競合検出・一括保存を維持する範囲で検討する。
- **9. DVCの全履歴取得**: 計算画面は全契約・限定ポイント・利用履歴、年表は全利用履歴を取得する。過去の利用が現在の残高へ影響するため、必要期間と繰越情報の扱いを決めてから取得範囲の限定を検討する。
- **期間クエリのインデックス読み取り（影響未計測）**: カレンダーの開始・終了日時の2項目に範囲条件があり、返却文書以外の読み取りも増える可能性がある。Query Explainで走査量を確認してから、クエリ・インデックスの変更要否を判断する。

### テストの準備と操作の共通化

- [カレンダーのテスト用ヘルパー](../test/unit/presentation/features/calendar/calendar_test_support.dart)を活用し、予定を開く操作や日付入力を共通化できる箇所を調べる。入力画面の表示確認では、対象の画面を直接描画できるか検討する。
- [コマンドの結合テスト](../test/integration/tools/)で繰り返す一時ディレクトリの作成、スクリプトの配置、外部コマンドの差し替え、後片付けを共通化する案を検討する。
- グループ・メンバー管理のNotifierテストで共通するProviderの監視開始、初回取得の待機、破棄をまとめられるか検討する。
- 各テストに検証対象と期待値を明記する。既存ヘルパーの整理で対応できる範囲を確認してから、横断的なテスト基盤の要否を判断する。
