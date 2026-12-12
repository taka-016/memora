# Memora MCP

Androidのdotから、指定したグループと年月のDVCポイント利用可能数を契約別に照会する試作です。対象年月は `YYYY-MM` で指定します。

照会できるのは、Memoraでログイン中の本人のメンバーが所属するグループです。

## Cloud Runの初回セットアップ

Google Cloud CLI、Docker Buildx、just、OpenSSLを用意します。MemoraのFirebaseプロジェクトで、Google CloudリソースとIAMを設定できるアカウントを使います。

1. リポジトリのルートで `just mcp-setup <プロジェクトID>` を実行します。ログインを求められたら、ブラウザーで対象プロジェクトを管理するGoogleアカウントにログインします。ブラウザーが自動で開かない場合は、端末に表示されたURLを開きます。請求先IDを求められたら、端末に表示された一覧から利用するIDを入力します。利用できる請求先がなければ、請求先アカウントの管理画面で「アカウントを作成」を選び、名前、国または組織、支払い情報を入力して請求を有効にします。作成後にコマンドを再実行します。[請求先アカウントの管理画面](https://console.cloud.google.com/billing)
2. 端末がGoogle OAuthクライアントIDの入力待ちになったら、[Google Auth Platformのブランディングを設定](#google-auth-platformのブランディング)します。
3. 同じプロジェクトの「クライアント」で「クライアントを作成」を押し、アプリケーションの種類を「ウェブ アプリケーション」にします。名前（例 `Memora MCP`）を入力し、「承認済みのリダイレクト URI」の「URIを追加」に、端末に表示された `https://memora-mcp-<プロジェクト番号>.<リージョン>.run.app/oauth/google/callback` をそのまま貼り付けます。「承認済みの JavaScript 生成元」は空欄のまま作成し、表示されたクライアントIDとクライアントシークレットを控えます。[Google Auth Platformのクライアント](https://console.cloud.google.com/auth/clients)
4. 対象が「外部」で公開ステータスが「テスト中」の場合は、「対象」→「テストユーザー」→「ユーザーを追加」から照合に使うGoogleアカウントのメールアドレスを登録できます。Memora MCPが要求する `openid` と `email` のみの場合、Googleの仕様上この登録は任意です。[Google Auth Platformの対象](https://console.cloud.google.com/auth/audience)・[テストユーザーの適用条件](https://support.google.com/cloud/answer/15549945)
5. Firebaseコンソールで同じプロジェクトを開き、「Authentication」→「Sign-in method」→「Google」を選びます。無効なら「有効にする」をオンにし、求められたらプロジェクトのサポートメールを選んで保存します。「Authentication」→「設定」→「承認済みドメイン」→「ドメインを追加」では、端末に表示された `memora-mcp-<プロジェクト番号>.<リージョン>.run.app` を追加します。ここには `https://` や `/oauth/google/callback` を含めず、ホスト名だけを入力します。[Firebaseコンソール](https://console.firebase.google.com/)
6. 端末に戻ってクライアントIDを入力し、続いてシークレットを求められたら入力します。セットアップが設定ファイルとGoogle Cloudのリソースを準備し、初回デプロイまで実行します。

環境変数は `services/mcp/cloud-run.<プロジェクトID>.<リージョン>.local.yaml` に保存します。再実行時は既存の設定ファイルとSecret Managerの値を使います。タイムゾーンなどを変える場合はこのファイルを編集して `just mcp-setup <プロジェクトID>` を再実行します。

### Google Auth Platformのブランディング

1. ブランディング画面を開き、画面上部のプロジェクト選択で `just mcp-setup` に指定したFirebaseプロジェクトを選びます。ブランディングはプロジェクト全体で共用します。既存のMemora用設定が表示されたら、内容を確認して手順3へ進みます。[Google Auth Platformのブランディング](https://console.cloud.google.com/auth/branding)
2. 未設定の場合は「開始」を押し、次の順で初期設定します。

   1. 「アプリ情報」の「アプリ名」に `memora` を入力し、「ユーザーサポートメール」で利用者からの問い合わせを受け取れるメールアドレスを選んで「次へ」を押します。
   2. 「対象」で、個人のGoogleアカウントや組織外のアカウントを使う場合は「外部」を選びます。Google Workspace組織のメンバーだけが使う場合は「内部」を選べます。「次へ」を押します。
   3. 「連絡先情報」に、Googleからの通知を受け取れる管理者のメールアドレスを入力して「次へ」を押します。
   4. 「完了」でGoogle APIサービスのユーザーデータポリシーを読み、同意したらチェックを入れて「続行」→「作成」を押します。[Google Auth Platformの初期設定](https://developers.google.com/workspace/guides/configure-oauth-consent?hl=ja)

3. 作成後に「ブランディング」を開き、各欄を確認します。新規設定を「外部」の「テスト中」で試す場合、ロゴと「アプリのドメイン」の3つのURLは空欄でも進められます。紹介ページを設定する場合は、先に「承認済みドメイン」で「ドメインを追加」を押し、表のホスト名を入力します。[ブランディングの項目と公開条件](https://support.google.com/cloud/answer/15549049)

   | 画面の項目 | Memoraで設定する内容 |
   | --- | --- |
   | アプリ名 | `memora`。Googleが同意画面に表示するアプリ名です。外部向け本番での表示にはブランド確認が必要です。 |
   | ユーザーサポートメール | 利用者からの問い合わせを受け取れる、プルダウンで選択可能なメールアドレス。 |
   | アプリのロゴ | 登録する場合は [Memoraのロゴ画像](../../docs/assets/memora_logo.png) をアップロードします。 |
   | 承認済みドメイン | 下の3つのURLを使う場合は `taka-016.github.io` を入力します。この欄にはホスト名だけを入れます。Googleがドメインを受け付けない場合、試作の初回設定ではこの追加と3つのURLの入力を省略できます。 |
   | アプリケーションのホームページ | `https://taka-016.github.io/memora/` |
   | アプリケーションのプライバシーポリシーのリンク | `https://taka-016.github.io/memora/privacy.html` |
   | アプリケーションの利用規約のリンク | `https://taka-016.github.io/memora/terms.html` |
   | デベロッパーの連絡先情報 | Googleからの通知を確認できる管理者のメールアドレス。 |

4. 変更した場合は「保存」を押し、初回セットアップのOAuthクライアント作成へ進みます。外部向け本番で同意画面にアプリ名やロゴを表示する場合は、Googleが所有権を確認できるドメインで各URLを用意し、Google Search Consoleでドメインを確認します。その後、ブランディング画面で「ブランディングを確認」（Verify Branding）を押し、審査が通ったら「ブランディングを公開」（Publish branding）を押します。[ブランド確認と公開の手順](https://developers.google.com/identity/verification/authentication-verification)

## Cloud Runの更新

`just mcp-deploy <プロジェクトID>` を実行します。イメージのビルド・登録・デプロイを一括実行し、Cloud Runに保存された設定を引き継ぎます。東京以外を使う場合は、初回セットアップと更新でプロジェクトIDの後ろに同じリージョンを指定します。

デプロイ用のjustレシピはリクエストベース課金と最小インスタンス数0を指定します。既存のFirestoreは東京リージョン（`asia-northeast1`）です。

- Cloud Runの無料枠は、Iowa基準の料金換算で月200万リクエスト、180,000 vCPU秒、360,000 GiB秒です。請求先アカウントで集計されます。ChatGPTへの外向き通信は転送先と通信量に応じて見積もります。[Cloud Run料金](https://cloud.google.com/run/pricing)
- Firestoreの無料対象データベースは、1日50,000ドキュメント読み取りまで無料です。1回の照会で対象グループの契約・利用履歴・期間限定ポイントを読み取ります。[Firestore料金](https://cloud.google.com/firestore/pricing)
- Artifact Registryのイメージ保管は、請求先アカウントあたり月0.5 GiBまで無料です。更新時は旧タグの保管量も含めて確認します。[Artifact Registry料金](https://cloud.google.com/artifact-registry/pricing)

## Androidのdotでの照合

1. Androidのdotと同じアカウントでChatGPTのWeb版を開き、「プラグイン」の「＋」から「カスタムMCPサーバーを追加」を選びます。名前を入力し、接続先URLには設定ファイルの `MEMORA_MCP_ISSUER` に `/mcp` を付けたURLを入力します。認証はOAuthを選び、クライアントIDは `memora-mcp`、クライアントシークレットは空欄にして、プラグインを作成します。[ChatGPTのプラグイン画面](https://chatgpt.com/plugins)
2. 管理画面に表示されるChatGPTのコールバックURLを、設定ファイルの `MEMORA_CHATGPT_REDIRECT_URI` と照合します。異なる場合は設定ファイルの値を管理画面に合わせ、初回と同じリージョンで `just mcp-setup <プロジェクトID>` を再実行します。Memoraで使うGoogleアカウントで接続します。
3. Androidのdotとの会話で、参照権限のあるグループIDと対象年月を指定して、契約別のDVCポイント利用可能数を尋ねます。
4. Memoraで同じグループ・年月を開き、契約名と利用可能数がすべて一致するか確認します。検証日・対象年月・一致の有無を記録します。
