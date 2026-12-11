# ToDo List

## dotからMemoraの処理結果を取得する試作

AndroidのdotからMCPを呼び、Memoraの既存処理を通した結果を取得できるか確かめる。ChatGPT Plusの個人ワークスペースでカスタムMCPを追加できることは確認済み。今回の完了条件は、架空データを使ったDVCポイントの計算結果をAndroidのdotとの会話で取得できること。実データへの接続、認証、Flutterアプリ全体の移動は試作後に進める。

- [既存のDVCポイント計算UseCase](../lib/application/usecases/dvc/calculate_dvc_point_table_usecase.dart)と計算に必要なDTOを、純Dartの `packages/memora_core/` へ移す。既存アプリと `services/mcp/` は各自の `pubspec.yaml` から同じパッケージを参照する。試作で共用するコードはこの処理の依存範囲に絞り、既存のDVC計算テストで結果が変わらないことを確認する。
- `services/mcp/` にDartのMCPサーバーを作り、Streamable HTTPの `/mcp` で読み取りツール `get_dvc_available_points` を公開する。入力は `YYYY-MM` 形式の対象年月とし、不正な形式や存在しない月は入力エラーにする。架空の契約と利用履歴を既存UseCaseへ渡し、対象年月と契約名ごとの利用可能数を返す。ツールは入力・出力の変換を担い、データの供給と計算の呼び出しは分けて、試作後に架空データの供給元を実データに差し替えられるようにする。
  - [既存の契約別計算テスト](../test/unit/application/usecases/dvc/dvc_contract_point_calculation_test.dart)と同じ2025年10月の例を使う。契約aは60ポイント中60ポイント、契約bは50ポイント中20ポイントを利用済みとし、aは0、bは30を返す。利用履歴を変えると結果が変わることも確認する。
- 架空データだけを使うサーバーをコンテナとしてCloud Runへデプロイする。請求先アカウントを設定し、リクエストベース課金、最小インスタンス数0で、無料枠とイメージ保管・外向き通信の費用を確認する。HTTPSエンドポイントをChatGPT Plusへ登録し、Androidのdotに「2025年10月に契約ごとに何ポイント使える？」と聞く。ツールの呼び出しと、aが0、bが30という結果を確認して記録する。[Cloud Runの料金](https://cloud.google.com/run/pricing)
  - 初めての利用者向けに `services/mcp/README.md` を作る。必要なツールとGoogle Cloudの初期設定、DartのHTTPサーバーのローカル起動・動作確認、コンテナのビルドとArtifact Registryへの登録、Cloud Runへの初回デプロイ・更新、ChatGPTへの登録とAndroidのdotでの確認手順を記載する。定型コマンドはjustfileを参照する。

### 試作成功後の展開

最終的にはMemoraの全機能をMCPから利用できるようにする。機能単位のツールからMemoraのUseCaseを呼び、ツールを追加して範囲を広げる。以下は試作成功後に着手する候補。残りの機能は、対象と完了条件を決めたうえで実装項目にする。

- Flutterアプリを `apps/memora/` へ移し、ドメイン層・アプリケーション層と共用できるFirestoreの取得・変換処理を `packages/memora_core/` にまとめる。Firestoreの接続・認証は実行環境ごとに組み立てる。justfile・CI・生成コード・アセットの参照先を更新し、AndroidのアプリID・署名、オンライン版とオフライン版の動作を維持する。アプリは共通処理を同一プロセス内で呼ぶ。
- 実データを扱う段階で、同じCloud RunサービスにChatGPTとのOAuth認可を追加し、既存のFirebase AuthenticationのGoogleログインでMemoraの利用者を確認する。検証したFirebase UIDにMCP用アクセストークンを対応付け、ツール呼び出しごとにトークンと対象グループの参照権限を確認する。Firebase・Cloud Run・ChatGPTで必要な認証設定と接続確認の手順をMCPのREADMEに追記する。[MCPの認証仕様](https://developers.openai.com/plugins/build/auth)
- Memoraの取得処理を使って指定期間に重なる予定・旅行・旅程を取得し、種別・件名・日時など予定確認に必要な項目を返す。繰り返し予定の展開、個別回の変更、旅行・旅程の変換はアプリと共用し、同じ期間を問い合わせたときにアプリと同じ予定が確認できるようにする。
- 指定したグループ・年月のDVCポイント利用可能数を契約別に返す。契約・利用履歴・期間限定ポイントを取得し、既存のDVCポイント計算をアプリとMCPで共用する。アプリ画面と計算結果が一致し、dotが旅行の日程と宿泊月の照会を組み合わせて回答できるようにする。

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
