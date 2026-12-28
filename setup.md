# セットアップ

## 前提条件

- リリースAPKの利用にはARM64（`arm64-v8a`）対応のAndroid端末が必要。
- ホスト：Docker Engine・Compose・Git・SSHクライアント、設定済みの`~/.gitconfig`。WSL2も利用可。
- 初回構築にはインターネット接続が必要。
- ホストにjust 1.59.0を導入（開発コンテナには導入済み）。

```bash
mkdir -p "$HOME/.local/bin"
curl -fsSL https://just.systems/install.sh -o /tmp/install-just.sh
bash /tmp/install-just.sh --tag 1.59.0 --to "$HOME/.local/bin"
rm /tmp/install-just.sh
export PATH="$HOME/.local/bin:$PATH"
```

PATHの設定はシェルの設定ファイルにも追加してください。

## 開発コンテナ

ホストのリポジトリルートで実行します。

```bash
just dev-up
just dev-shell
```

- コンテナ用の環境変数：初回起動時に作成される`docker/.env`に設定。
- 作業ディレクトリ：`/workspaces/memora`。
- SSH接続（VS CodeのRemote-SSHも利用可）：

```bash
ssh -i ssh_keys/memora_ed25519 -p 2222 root@localhost
cd /workspaces/memora
```

### Codex CLI

開発コンテナでは `codex` を利用できます。`~/.codex` は名前付きボリュームに保存され、コンテナを再作成しても引き継がれます。データを残す場合は `just dev-stop` で停止してください。

[Codex CLI](https://developers.openai.com/codex/skills) はリポジトリ内で起動すると [`.agents/skills/`](./.agents/skills/) の共通スキルを検出します。プロジェクトの信頼を求められた場合は、内容を確認してから許可してください。

### 閲覧用SSH

1. Dockerホストで `just ssh-key ssh_keys/ssh_view_ed25519` を実行する。既存の閲覧用SSH鍵を使う場合は、公開鍵1行を `ssh_keys/ssh_view_ed25519.pub` に置く。
2. Dockerホストで `just dev-up` を実行する。開発コンテナの起動時に `2223` が公開され、登録した公開鍵でログインできる。公開鍵を追加・変更した場合は開発コンテナを再起動する。
3. Dockerホスト上のSSHクライアントで、専用の秘密鍵を指定し `ssh -T -i ssh_keys/ssh_view_ed25519 -p 2223 ssh-view@127.0.0.1 help` を実行する。コマンドを省略してもヘルプを表示する。

| コマンド | 取得内容 |
| --- | --- |
| `help` | コマンドと引数の使い方 |
| `status` | 最新セッション、Gitの変更概要、最近のコミット |
| `sessions [開始日 [終了日]]` | Memoraで開始したセッションのIDと更新時刻。日付はコンテナのタイムゾーンで `YYYY-MM-DD` を指定し、両端を含む |
| `session latest` | 最新セッションのユーザーの指示とCodexの回答 |
| `session <ID>` | ユーザーの指示とCodexの回答 |
| `files` | 公開対象の追跡ファイルのパス一覧 |
| `file <リポジトリ相対パス>` | Gitで追跡されている1 MiB以下のテキストファイル |
| `search sessions <キーワード>` | 会話に一致したセッションのID |
| `search files <キーワード>` | 一致したファイルのパスと行番号 |

検索は大文字と小文字を区別せず、一致を最大50件返します。会話本文は入力・回答どおりに返します。ファイルでは既知の形式の認証情報を伏せます。出力は要求の都度生成します。

## 認証用のSSH設定

TermuxなどからSSHで接続する場合は、ブラウザーを使う端末の `~/.ssh/config` で開発コンテナ用の `Host` に以下を追加する。ホスト名、接続先ポート、鍵は普段のSSH設定を使う。

```sshconfig
  LocalForward 127.0.0.1:53682 127.0.0.1:53682
  LocalForward 127.0.0.1:8085 127.0.0.1:8085
  LocalForward 127.0.0.1:9005 127.0.0.1:9005
  LocalForward 127.0.0.1:1455 127.0.0.1:1455
```

SSHで接続し直し、コンテナ内で `just auth` からサービスを選ぶ。表示された認証URLをSSHクライアントと同じ端末のブラウザーで開き、認証が終わるまでSSH接続を維持する。

| ポート | 認証コマンド | 用途 |
| --- | --- | --- |
| 53682 | `just auth drive` | リリースAPKのアップロード |
| 8085 | `just auth gcloud` | リリース時の採番、Cloud Runのデプロイ |
| 9005 | `just auth firebase` | Cloud Functions、Firestoreルール・インデックスのデプロイ |
| 1455 | `just auth codex` | Codex CLI |

`just auth gcloud` のログにブラウザーを開いたと表示される場合も、端末に出たURLを手元のブラウザーで開く。Google Cloud CLIとFirebase CLIは、認証用ポートが使用中だと別のポートを選ぶ。認証URLの `redirect_uri` に別のポートが表示された場合は、そのポートを追加で転送する。

## アプリの初期設定

開発コンテナのリポジトリルートで実施します。

1. `cp .env.example .env`でアプリ設定を作り、`GOOGLE_PLACES_APIKEY`を設定する（`docker/.env`とは別）。
2. `just pub-get`で依存関係を取得する。
3. `just generate --delete-conflicting-outputs`で設定コードを生成する。
4. 成功後、機密情報を含む設定ファイルを`rm .env`で削除する。
5. Google Cloud ConsoleでMaps SDK for Android・Places API (New)を有効にする。
6. `android/local.properties`に`MAPS_API_KEY=<APIキー>`を設定し、アプリを再ビルドする。

## Firebaseの設定

1. [Firebase Console](https://console.firebase.google.com/)でプロジェクトを作成する。
2. AuthenticationのGoogle認証、Firestore Database（本番モード）、Identity Toolkit API、Token Service APIを有効にする。
3. [Google Cloud CLI](https://cloud.google.com/sdk/docs/install)を用意し、必要なFirestoreセキュリティルールを設定する。
4. `just setup-cloud`で「すべて実行」を選び、ログイン・プロジェクト選択・設定生成を進める。APIキーの入力時は、下表のFirebase用キーを指定する。
5. 設定更新後、アプリを再ビルドする。

APIキーはGoogle Cloudの「APIとサービス → 認証情報」で確認する。Firebase用とMaps用は用途が異なるため、次のように使い分ける。

| 用途 | このプロジェクトのキー名 | 設定先 |
| --- | --- | --- |
| Firebaseの認証・接続 | `firebase for memora` | `just setup-cloud`のAPIキー入力（環境変数`FIREBASE_API_KEY`でも指定可） |
| 地図表示・位置検索 | `maps for memora` | `android/local.properties`の`MAPS_API_KEY`と、初期設定時の`.env`の`GOOGLE_PLACES_APIKEY` |

Firebase用キーにはIdentity Toolkit API・Token Service API・Firebase Installations APIを許可する。Androidアプリ制限を設定する場合は、使用するapplication IDと署名証明書のSHA-1も登録する。Maps用キーをFirebase認証に使うと、ログイン時に`SignInWithPassword are blocked`などのエラーになる。

同じFirebaseプロジェクトにリリース用 `io.github.taka016.memora` とデバッグ用 `io.github.taka016.memora.debug` を登録し、両方を含む`google-services.json`を共用する。Firebase用・Maps用キーのAndroidアプリ制限には、それぞれのapplication IDと使用する署名証明書のSHA-1を登録する。

Googleログインには、Firebaseの各Androidアプリへの署名証明書のSHA-1登録と、Google認証を有効にした後の`google-services.json`が必要。JSONにWeb OAuthクライアント（`client_type: 3`）を含める。既存利用者は、同じFirebase UIDへGoogle認証を連携してから利用する。[公式手順](https://firebase.google.com/docs/auth/flutter/federated-auth)

`google-services.json`をダウンロードし直した場合も、含まれるキーがFirebase用とは限らない。先頭のキーをそのまま採用せず、次の手順でFirebase用キーを反映する。

1. 新しいJSONを`android/app/google-services.json`へ配置する。
2. 同じFirebase Androidアプリの設定を置き換えた場合は、`just setup-cloud api-key`でFirebase用キーを入力する。application IDの変更などでFirebase Androidアプリを追加した場合は、`just setup-cloud configure`で対象アプリの設定を生成し、Firebase用キーを入力する。
3. アプリを再ビルドする。

キーはJSON内のリリース用・デバッグ用アプリと`lib/firebase_options.dart`へ反映される。Dart設定も1ファイルで共用し、デバッグ実行ではデバッグ用、release・profile実行ではリリース用のFirebase App IDを選ぶ。既存ファイルの削除は不要。

設定・認証時の注意：

- Google Cloud認証にはFirestore読み書き権限（`roles/datastore.user`など）のある管理用アカウントを使う。Firebase CLIとは別認証で、表示されたURLをブラウザーで開いてログインする。認証済みなら再ログインは不要。
- 接続先は`.firebaserc`の`projects.default`。アクセストークンは自動取得する。CIでは`FIRESTORE_ACCESS_TOKEN`に有効なOAuthアクセストークンを指定可。
- 初回のビルド番号変更・Firestore文書登録は不要。最低対応ビルド番号は配布後に旧版を停止するときだけ設定する。

### Cloud Functionsの初回設定

1. Node.js 24、npm、jq、Firebase CLI、Google Cloud CLIを用意し、`just auth gcloud` と `just auth firebase` でログインする。
2. 対象のFirebaseプロジェクトで請求先の確認・紐づけ、APIの有効化、サービスアカウントとIAMの管理、FunctionsのデプロイとArtifact Registryの削除ポリシー設定ができることを確認する。
3. `just functions-setup <プロジェクトID>` を実行する。請求先が未設定の場合は、利用する請求先IDを入力する。Blazeプランでは利用量に応じて料金が発生する。

MCPの設定は不要。権限の反映待ちで失敗した場合は、反映後に同じコマンドを再実行する。

### 所属制限

所属変更後は、発行済みのIDトークンが失効するまで最大約1時間、変更前の権限で記録にアクセスできる。

## リリースAPKをGoogle Driveにアップロードする

初回はGoogle Driveへの接続に使う専用のOAuthクライアントを登録し、開発コンテナで認証する。SSH接続から認証する場合は、先に[ポート転送](#認証用のssh設定)を設定する。Google Cloud Consoleの各画面では同じプロジェクトを選ぶ。

1. プロジェクトを選ぶか作成し、Google Drive APIを有効にする。[Google Drive API](https://console.cloud.google.com/apis/library/drive.googleapis.com)
2. 同意画面を設定する。
   1. ブランディング画面で、未設定の場合は「開始」を押す。「アプリ情報」でアプリ名（例 `Memora APK配布`）とユーザーサポートメールを入力し、「次へ」を押す。[ブランディング](https://console.developers.google.com/auth/branding)
   2. 個人のGoogleアカウントで使う場合は「対象」で「外部」を選び、「次へ」を押す。「連絡先情報」に通知を受け取るメールアドレスを入力し、「次へ」を押す。ユーザーデータポリシーを確認して同意し、「続行」→「作成」を押す。すでに同意画面を設定済みなら、ここまでの入力は省ける。
   3. 公開ステータスが「テスト」の場合は、「テストユーザー」→「ユーザーを追加」で、配布先のGoogle Driveに書き込むアカウントのメールアドレスを追加して保存する。テスト中の認証は7日で失効する。継続利用する場合はアプリを公開する。[対象](https://console.developers.google.com/auth/audience)
   4. データアクセス画面で「スコープを追加または削除」を押し、`https://www.googleapis.com/auth/drive` を追加する。「更新」を押し、「データアクセス」画面で保存する。[データアクセス](https://console.developers.google.com/auth/scopes)
3. OAuthクライアントの作成画面で「デスクトップ アプリ」を選ぶ。名前を付けて作成し、表示されるクライアントIDとクライアントシークレットを控える。[OAuthクライアントを作成](https://console.cloud.google.com/auth/clients/create)
4. コンテナ内で `just auth drive` を実行し、新規リモート（`n`）を作成する。名前とストレージの種類はどちらも `drive`（Google Drive）を指定する。`client_id` と `client_secret` に手順3で控えた値を入力する。
   1. `scope` は `drive` を選ぶ。認証するアカウントがアクセスできるDrive上のファイルを読み書きする権限で、既存の配布先フォルダへの書き込みに使う。
   2. `service_account_file>` は空欄のままEnterを押す。
   3. `Edit advanced config?` は `n` を選ぶ。
   4. `Use auto config?`（またはブラウザーで自動認証するかの質問）は `y` を選ぶ。SSH接続では、先に設定したポート転送を使う。
5. 表示されたURLをブラウザーで開き、配布先に書き込めるGoogleアカウントでログインする。
   1. 「このアプリは Google で確認されていません」と表示されることがある。「外部」で作成したOAuthアプリが `drive` 権限を要求し、Googleの審査を受けていない場合に表示される。Googleのログイン画面で、手順2で設定したアプリ名とログイン中のアカウントを確認できたら、「詳細」から自分のアプリに進み、アクセスを許可する。[Googleの未確認アプリの説明](https://support.google.com/cloud/answer/7454865?hl=ja)
   2. コンテナに戻り、`Got code` が表示されたら `Configure this as a Shared Drive (Team Drive)?` に答える。マイドライブのフォルダを使う場合は `n` を入力してEnterを押す。家族に共有したマイドライブのフォルダも `n`。Google Workspaceの共有ドライブに配布する場合は `y` を選び、対象の共有ドライブを指定する。
   3. `Configuration complete.` と `Options:` が表示されたら、末尾の `Keep this "drive" remote?` に答える。`y/e/d>` で **`y` を入力してEnter** を押すと保存される。`Options:` に表示される `client_secret` と `token` は、画面を共有するときに伏せる。
   4. 設定メニューに戻ったら、`q` を入力してEnterを押し、`just auth drive` を終了する。認証設定はコンテナを再作成しても引き継がれる。

`just release` を実行すると、配布先が未設定の場合にフォルダ選択画面が開く。上下キーで選択し、EnterでGoogle Drive内のフォルダを開く。名前を入力すると候補を絞り込める。「このフォルダを使う」を選ぶと配布先を保存してビルドを開始する。Escで中止できる。

次回からは `just release` で保存済みのフォルダに配布する。配布先を変更するときは `just release --drive` を実行する。配布先はrcloneと同じボリュームに保存され、コンテナを再作成しても引き継がれる。その回だけアップロードを省くには `just release --local` を実行する。

従来の `MEMORA_RELEASE_DRIVE_DESTINATION` に空でない値を設定している場合、通常の `just release` ではその値が優先される。選択したフォルダを使う場合は、その環境変数の設定を解除する。

ビルド成功後に配布用APKをアップロードする。同じ名前のAPKが保存先にある場合は上書きされる。転送に失敗した場合は、表示されたコマンドで保存済みのAPKを再送できる。

## 紹介ページ・ポリシーの公開

公開対象は`docs/`のみ。運営者名・問い合わせ先・情報の取扱いを確認してから公開してください。

1. ページの変更を`main`へ反映する。
2. [Pages設定](https://github.com/taka-016/memora/settings/pages)を「Deploy from a branch」・`main`・`/docs`にする。
3. 公開後に以下のページが開けることを確認する。

- [ホームページ](https://taka-016.github.io/memora/)
- [プライバシーポリシー](https://taka-016.github.io/memora/privacy.html)
- [利用規約](https://taka-016.github.io/memora/terms.html)
