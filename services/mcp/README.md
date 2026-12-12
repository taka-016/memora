# Memora MCP

Androidのdotから、指定したグループと年月のDVCポイント利用可能数を契約別に照会する試作です。対象年月は `YYYY-MM` で指定します。

照会できるのは、Memoraでログイン中の本人のメンバーが所属するグループです。

## Cloud Runの初回セットアップ

### 事前準備

1. Memoraのオンライン版が接続しているFirebaseプロジェクトを開きます。歯車の「プロジェクトの設定」→「全般」→「プロジェクト ID」を控えます。「Firestore Database」→「データ」に照合対象のグループとDVCデータがあるプロジェクトを使います。[Firebaseコンソール](https://console.firebase.google.com/)
2. リポジトリのルート（`justfile` があるフォルダ）を端末で開きます。開発コンテナを使う場合は、ルートREADMEの手順に沿ってホストで `just dev-up` → `just dev-shell` を実行します。以下を実行し、必要なコマンドが使えること、Dockerに接続できること、Buildxの `Platforms` に `linux/amd64` があることを確認します。[開発コンテナ](../../README.md#開発コンテナ)・[Google Cloud CLIの導入](https://docs.cloud.google.com/sdk/docs/install)・[Buildxの対応プラットフォーム](https://docs.docker.com/build/building/multi-platform/)

   ```bash
   gcloud --version
   docker info --format '{{.ServerVersion}}'
   docker buildx inspect --bootstrap
   just --version
   openssl version
   curl --version
   ```

3. 対象プロジェクトでFirebase Authenticationの設定、APIの有効化、Cloud Runへのデプロイ、IAM設定ができるGoogleアカウントを用意します。請求先が未設定なら、プロジェクトと利用する請求先アカウントをリンクできる権限も必要です。[請求先のリンクに必要な権限](https://docs.cloud.google.com/billing/docs/how-to/modify-project)

### セットアップ開始と請求先の設定

1. リポジトリのルートで `just mcp-setup <プロジェクトID>` を実行します。`<プロジェクトID>` は「事前準備」で控えた値に置き換えます。リージョンの既定値は東京（`asia-northeast1`）です。別のリージョンを使う場合はプロジェクトIDの後ろに指定し、以後も同じ値を使います。
2. Google Cloud CLIへのログインを求められたら、対象プロジェクトを管理できるGoogleアカウントでログインします。ブラウザーが自動で開かない場合は端末に表示されたURLを開きます。別のGoogleアカウントで認証済みの場合は `gcloud auth login` で使うアカウントを選び、セットアップを再実行します。
3. 「利用する請求先IDを入力してください」と表示されたら、端末の一覧で利用する請求先の `ACCOUNT_ID` を入力します。利用できる請求先がない場合は、コマンドを中断し、管理画面で「アカウントを作成」を選びます。名前、画面で求められる国または組織、支払い情報を入力し、請求を有効にしてから同じコマンドを再実行します。[請求先アカウントの管理画面](https://console.cloud.google.com/billing)
4. 端末に「承認済みのリダイレクトURI」「Firebase Authenticationの承認済みドメイン」「Google OAuthクライアントIDを入力してください」が表示されたら、そのまま待機させます。画面を閉じず、続くブランディング、OAuthクライアント、Firebase Authenticationの設定をブラウザーで進めます。途中からの再実行では、保存済みの設定に応じて入力が省略されます。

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

4. 変更した場合は「保存」を押し、[Google OAuthクライアントの作成](#google-oauthクライアントの作成)へ進みます。外部向け本番で同意画面にアプリ名やロゴを表示する場合は、Googleが所有権を確認できるドメインで各URLを用意し、Google Search Consoleでドメインを確認します。その後、ブランディング画面で「ブランディングを確認」（Verify Branding）を押し、審査が通ったら「ブランディングを公開」（Publish branding）を押します。[ブランド確認と公開の手順](https://developers.google.com/identity/verification/authentication-verification)

### Google OAuthクライアントの作成

1. クライアント画面を開き、上部のプロジェクトが「事前準備」で控えたIDと一致することを確認します。「クライアントを作成」を押します。[Google Auth Platformのクライアント](https://console.cloud.google.com/auth/clients)
2. 次の値を入力して「作成」を押します。「ウェブ アプリケーション」用のクライアントを新しく作成します。[Googleのウェブサーバー用OAuthクライアント作成手順](https://developers.google.com/identity/protocols/oauth2/web-server)

   | 画面の項目 | 入力する値 |
   | --- | --- |
   | アプリケーションの種類 | ウェブ アプリケーション |
   | 名前 | `Memora MCP` |
   | 承認済みの JavaScript 生成元 | 空欄 |
   | 承認済みのリダイレクト URI | 「URIを追加」を押し、端末の「承認済みのリダイレクトURI」に表示されたURL全体を貼り付けます。形式は `https://memora-mcp-<プロジェクト番号>.<リージョン>.run.app/oauth/google/callback` です。 |

3. 作成完了画面でクライアントIDとクライアントシークレットを控えます。両者は後でセットアップの端末に入力します。シークレットは作成画面を閉じる前に控え、手元で管理します。
4. 「対象」の公開ステータスを確認します。「外部」の「テスト中」でテストユーザーを登録する場合は、「テストユーザー」→「ユーザーを追加」で照合に使うGoogleアカウントのメールアドレスを入力して「保存」を押します。Memora MCPが要求するのは `openid` と `email` のため、Googleのテストユーザー登録は任意です。「内部」の場合は、プロジェクトのGoogle Workspace組織のアカウントを使います。[Google Auth Platformの対象](https://console.cloud.google.com/auth/audience)・[テストユーザーの適用条件](https://support.google.com/cloud/answer/15549945)

### Firebase Authenticationの設定

1. Firebaseコンソールで同じプロジェクトを開き、サイドバーの「Authentication」→「Sign-in method（ログイン方法）」を選びます。初回は「始める」を押してから開きます。[Firebaseコンソール](https://console.firebase.google.com/)
2. プロバイダ一覧で「Google」を選びます。一覧に表示されていなければ「新しいプロバイダを追加」→「Google」を選びます。「有効にする」をオンにし、求められたらプロジェクトのサポートメールを選んで「保存」を押します。Googleが有効と表示されることを確認します。[FirebaseのGoogleログイン設定](https://firebase.google.com/docs/auth/web/google-signin)
3. 「Authentication」→「設定」→「承認済みドメイン」→「ドメインを追加」を開きます。端末の「Firebase Authenticationの承認済みドメイン」に表示されたホスト名（`memora-mcp-<プロジェクト番号>.<リージョン>.run.app`）を入力して「追加」を押します。一覧に追加された値が端末のホスト名と一致することを確認します。入力欄にはホスト名だけを入れます。[Firebaseの承認済みドメイン設定](https://firebase.google.com/docs/auth/web/email-link-auth)

### 端末への入力とデプロイ確認

1. 待機中の端末に戻り、Google OAuthのクライアントID（末尾が `.apps.googleusercontent.com`）を入力してEnterを押します。続いて「Google OAuthクライアントのシークレットを入力してください」と表示されたら、控えたシークレットを入力してEnterを押します。入力した文字は画面に表示されません。
2. デプロイが完了したら、Cloud Runで対象プロジェクトとリージョンのサービス一覧から `memora-mcp` を開きます。「リビジョン」で新しいリビジョンが正常に起動したことを確認します。失敗した場合は端末のエラーを確認し、権限や入力を修正したあと同じ `just mcp-setup` を再実行します。設定ファイルと作成済みのSecret Managerの値は再利用されます。[Cloud Runのサービス一覧](https://console.cloud.google.com/run)
3. `services/mcp/cloud-run.<プロジェクトID>.<リージョン>.local.yaml` を開き、`MEMORA_MCP_ISSUER` の値を控えます。下の例のURLをこの値に置き換えて実行します。1つ目はHTTP 200とOAuthの接続情報、2つ目は認証前なのでHTTP 401が返れば、ChatGPTの登録に進めます。

   ```bash
   memora_mcp_url='https://memora-mcp-<プロジェクト番号>.<リージョン>.run.app'
   curl -i "$memora_mcp_url/.well-known/oauth-protected-resource/mcp"
   curl -i "$memora_mcp_url/mcp"
   ```

## ChatGPTへの登録

1. Androidのdotで使うChatGPTと同じアカウント・ワークスペースでChatGPTのWeb版を開きます。「プラグイン」の「＋」から「カスタムMCPサーバーを追加」を選びます。追加の項目が表示されない場合は、選択中のワークスペースと、そのワークスペースでカスタムMCPを追加できる権限を確認します。[ChatGPTのプラグイン画面](https://chatgpt.com/plugins)・[カスタムMCPの追加権限](https://help.openai.com/en/articles/12584461-connecting-custom-mcp-servers-in-chatgpt)
2. 次の値を入力します。画面の確認事項を読み、同意する場合はチェックを入れて「プラグインとして作成」を押します。[ChatGPTの登録画面と操作手順](https://developers.openai.com/api/docs/guides/custom-mcp-server)

   | 画面の項目 | 入力する値 |
   | --- | --- |
   | 名前 | `Memora MCP` |
   | 説明（任意） | 指定したグループと年月のDVCポイント利用可能数を契約別に照会する。 |
   | 接続先 | 設定ファイルの `MEMORA_MCP_ISSUER` に `/mcp` を付けたURL |
   | 認証 | OAuth |
   | OAuthクライアントID | 設定ファイルの `MEMORA_CHATGPT_CLIENT_ID`（初期値は `memora-mcp`） |
   | OAuthクライアントシークレット | 空欄 |

3. 管理画面に表示されるChatGPTのコールバックURLを、設定ファイルの `MEMORA_CHATGPT_REDIRECT_URI` と照合します。異なる場合は、設定ファイルを画面のURLに合わせ、同じプロジェクトID・リージョンで `just mcp-setup` を再実行してから接続をやり直します。[ChatGPTのOAuthコールバックURL](https://developers.openai.com/plugins/build/auth#redirect-url)
4. Googleログインの画面が表示されたら、Memoraのオンライン版で参照対象のグループを開けるGoogleアカウントを選びます。接続後にツール一覧で `get_dvc_available_points` を確認します。プラグインの詳細画面にインストールのボタンが表示される場合は押します。Web版で新しい会話を開き、入力欄で `@` を入力して `Memora MCP` を選べることを確認します。時間が経って再接続を求められた場合も、同じGoogleアカウントを選びます。[ChatGPTでの接続確認](https://developers.openai.com/plugins/deploy/connect-chatgpt)

## Androidのdotでの照合

1. Memoraオンライン版の年表で、Googleログインした本人が所属し、DVC契約が登録されているグループを選びます。グループIDが分からない場合は、Firebaseコンソールの「Firestore Database」→「データ」→ `groups` を開き、`name` が対象グループ名と一致するドキュメントのIDを控えます。[Firebaseコンソール](https://console.firebase.google.com/)
2. AndroidのdotでChatGPTと同じアカウント・ワークスペースを使用し、会話で「グループID `<グループID>` の `2026-12` のDVCポイント利用可能数を、Memora MCPで契約別に調べて」のように尋ねます。年月は、照合する対象を `YYYY-MM` で指定します。
3. Memoraの年表で対象グループを開き、左端の「DVC」行の鉛筆アイコンを押します。DVCポイント計算画面で同じ年月の「利用可能ポイント」のセルを押します。「利用可能ポイント内訳」でユースイヤー別の残りと期間限定ポイントを契約ごとに合計し、dotの回答と比較します。内訳の合計がセルの値と一致しない年月には使い越しが含まれるため、初回の契約別照合では両者が一致する年月を選びます。検証日・対象年月・一致の有無を記録します。

### 照合までに詰まったとき

| 症状 | 確認すること |
| --- | --- |
| Googleログイン画面に `redirect_uri_mismatch` が出る | Google Auth Platformの「クライアント」で `Memora MCP` を開きます。「承認済みのリダイレクト URI」が端末に表示された `https://…/oauth/google/callback` と完全に一致するか確認します。[GoogleのリダイレクトURI要件](https://developers.google.com/identity/protocols/oauth2/web-server) |
| Googleログイン後にChatGPTに戻れない | ChatGPTの管理画面に表示されたコールバックURLと `MEMORA_CHATGPT_REDIRECT_URI` を照合します。Firebase Authenticationでは、Googleが有効で、Cloud Runのホスト名が承認済みドメインに追加されているか確認します。 |
| 接続できるがグループを参照できない | Googleログインで選んだアカウントでMemoraのオンライン版を開き、対象グループが表示されることを確認します。ChatGPTに渡したグループIDはFirestoreの `groups` のドキュメントIDと照合します。 |
| ChatGPTのWeb版ではツールを使えるがdotで呼び出せない | Android側のChatGPTアカウントとワークスペースを確認し、再接続を求められたら同じGoogleアカウントで接続します。dotの回答に実データが返るまで、Androidでの照合結果は未確認として記録します。 |

## Cloud Runの更新

1. リポジトリのルートで、初回と同じプロジェクトID・リージョンを使い `just mcp-deploy <プロジェクトID> <リージョン>` を実行します。東京の場合はリージョンを省略できます。設定を変更するときはローカルの設定ファイルを編集し、同じプロジェクトID・リージョンで `just mcp-setup` を再実行します。
2. 更新後、[デプロイ確認](#端末への入力とデプロイ確認)の手順2・3で新しいリビジョンと接続先を確認し、Androidのdotで照合します。

デプロイ用のjustレシピはリクエストベース課金と最小インスタンス数0を指定します。既存のFirestoreは東京リージョン（`asia-northeast1`）です。

- Cloud Runの無料枠は、Iowa基準の料金換算で月200万リクエスト、180,000 vCPU秒、360,000 GiB秒です。請求先アカウントで集計されます。ChatGPTへの外向き通信は転送先と通信量に応じて見積もります。[Cloud Run料金](https://cloud.google.com/run/pricing)
- Firestoreの無料対象データベースは、1日50,000ドキュメント読み取りまで無料です。1回の照会で対象グループの契約・利用履歴・期間限定ポイントを読み取ります。[Firestore料金](https://cloud.google.com/firestore/pricing)
- Artifact Registryのイメージ保管は、請求先アカウントあたり月0.5 GiBまで無料です。更新時は旧タグの保管量も含めて確認します。[Artifact Registry料金](https://cloud.google.com/artifact-registry/pricing)
