# Memora MCP

Androidのdotから、指定したグループと年月のDVCポイント利用可能数を契約別に照会する試作です。対象年月は `YYYY-MM` で指定します。

照会できるのは、Memoraでログイン中の本人のメンバーが所属するグループです。

## Cloud Runの初回セットアップ

### 事前準備

1. Memoraのオンライン版が接続しているFirebaseプロジェクトを開きます。歯車の「プロジェクトの設定」→「全般」→「プロジェクト ID」を控えます。「Firestore Database」→「データ」に照合対象のグループとDVCデータがあるプロジェクトを使います。[Firebaseコンソール](https://console.firebase.google.com/)
2. リポジトリのルート（`justfile` があるフォルダ）を端末で開きます。開発コンテナを使う場合は、ルートREADMEの手順に沿ってホストで `just dev-up` → `just dev-shell` を実行します。以下を実行し、必要なコマンドが使えること、Dockerに接続できること、Buildxの `Platforms` に `linux/amd64` があることを確認します。[開発コンテナ](../../README.md#開発コンテナ)・[Google Cloud CLIの導入](https://docs.cloud.google.com/sdk/docs/install)・[Buildxの対応プラットフォーム](https://docs.docker.com/build/building/multi-platform/)

   ```bash
   gcloud --version
   firebase --version
   docker info --format '{{.ServerVersion}}'
   docker buildx inspect --bootstrap
   just --version
   openssl version
   jq --version
   curl --version
   ```

3. 対象プロジェクトでFirebase Authenticationの設定、APIの有効化、Cloud Runへのデプロイ、Firestoreデータベース・ルール・TTLの設定、IAM設定ができるGoogleアカウントを用意します。Firebase CLIも同じプロジェクトにアクセスできるアカウントで `firebase login` を実行します。請求先が未設定なら、プロジェクトと利用する請求先アカウントをリンクできる権限も必要です。[請求先のリンクに必要な権限](https://docs.cloud.google.com/billing/docs/how-to/modify-project)

### 1. 端末で `just mcp-setup` を実行する

リポジトリのルートで、1行目の引用符の中を「事前準備」で控えたプロジェクトIDに置き換えて実行します。リージョンの既定値は東京（`asia-northeast1`）です。別のリージョンを使う場合は、2行目の末尾にリージョンを指定します。

```bash
memora_project_id='ここにプロジェクトIDを貼り付ける'
just mcp-setup "$memora_project_id"
```

セットアップで作成する `services/mcp/cloud-run.<プロジェクトID>.<リージョン>.local.yaml` はGitの管理対象外です。設定が1件なら、以降は `just mcp-setup` と `just mcp-deploy` がファイル名からプロジェクトIDとリージョンを取得します。設定が複数ある場合は、どちらのコマンドにも `<プロジェクトID> <リージョン>` を指定してください。プロジェクトIDだけを指定すると東京を使います。

- **Google Cloudへのログイン画面が開いたら**、対象プロジェクトを管理できるGoogleアカウントでログインします。ブラウザーが自動で開かない場合は端末に表示されたURLを開きます。別のアカウントがすでに有効な場合は、`gcloud auth login` で使うアカウントを選んでからセットアップを再実行します。
- **「利用する請求先IDを入力してください。」で止まったら**、直前に表示された一覧の `ACCOUNT_ID` を端末に入力してEnterを押します。利用できる請求先がない場合は、`Ctrl+C` で中断します。請求先アカウントの管理画面で「アカウントを作成」を選び、名前、画面で求められる国または組織、支払い情報を入力します。作成後、同じコマンドを実行し、一覧に出たIDを入力します。[請求先アカウントの管理画面](https://console.cloud.google.com/billing)

認証済みのアカウントやリンク済みの請求先がある場合、対応する入力は省略されます。

### 2. 「Google OAuthクライアントIDを入力してください。」でブラウザーに移る

初回は、端末に次のように表示されます。数字とリージョンは例です。

```text
Google Auth Platformでウェブアプリ用のOAuthクライアントを作成してください。
承認済みのリダイレクトURI: https://memora-mcp-123456789012.asia-northeast1.run.app/oauth/google/callback
Firebase Authenticationの承認済みドメイン: memora-mcp-123456789012.asia-northeast1.run.app
Google OAuthクライアントIDを入力してください。
```

**端末は入力待ちのまま開いておきます。** この待ち時間に、ブラウザーで以下の1〜3を済ませます。端末へクライアントIDを入力するのは4です。

1. **Google Auth Platformでブランディングを確認します。** 画面上部で、コマンドに指定したFirebaseプロジェクトを選びます。ブランディングはプロジェクト全体で共用します。既存のMemora用設定が表示されたら、内容を確認して次のOAuthクライアント作成へ進みます。[Google Auth Platformのブランディング](https://console.cloud.google.com/auth/branding)

   未設定で「開始」が表示された場合は、次の順に入力します。

   1. 「アプリ情報」で「アプリ名」に `memora` を入力し、「ユーザーサポートメール」で利用者からの問い合わせを受け取れるアドレスを選んで「次へ」を押します。
   2. 「対象」で、個人のGoogleアカウントや組織外のアカウントを使う場合は「外部」を選びます。Google Workspace組織のメンバーだけが使う場合は「内部」を選べます。「次へ」を押します。
   3. 「連絡先情報」に、Googleからの通知を受け取れる管理者のメールアドレスを入力して「次へ」を押します。
   4. 「完了」でGoogle APIサービスのユーザーデータポリシーを読み、同意したらチェックを入れて「続行」→「作成」を押します。[Google Auth Platformの初期設定](https://developers.google.com/workspace/guides/configure-oauth-consent?hl=ja)

   新規設定を「外部」の「テスト中」で試す場合、ロゴと紹介ページのURLは空欄で進められます。入力する場合は「ブランディング」に戻り、次の順で設定して「保存」を押します。[ブランディングの項目と公開条件](https://support.google.com/cloud/answer/15549049)

   | 画面の項目 | 入力する値 |
   | --- | --- |
   | アプリのロゴ | [Memoraのロゴ画像](../../docs/assets/memora_logo.png) |
   | 承認済みドメイン | 「ドメインを追加」を押して `taka-016.github.io` を入力します。ドメインが受け付けられない場合、試作ではこの追加と以下の3つのURLの入力を省略できます。 |
   | アプリケーションのホームページ | `https://taka-016.github.io/memora/` |
   | アプリケーションのプライバシーポリシーのリンク | `https://taka-016.github.io/memora/privacy.html` |
   | アプリケーションの利用規約のリンク | `https://taka-016.github.io/memora/terms.html` |

   外部向け本番で同意画面にアプリ名やロゴを表示する場合は、Google Search Consoleで所有権を確認できるドメインで各URLを用意します。ブランディング画面で「ブランディングを確認」（Verify Branding）を押し、審査が通ったら「ブランディングを公開」（Publish branding）を押します。[ブランド確認と公開の手順](https://developers.google.com/identity/verification/authentication-verification)

2. **Google OAuthクライアントを作ります。** 同じプロジェクトで「クライアント」を開いて「クライアントを作成」を押し、次の値で作成します。端末の表示から使うのは **「承認済みのリダイレクトURI」** の行です。[Google Auth Platformのクライアント](https://console.cloud.google.com/auth/clients)

   | 画面の項目 | 入力する値 |
   | --- | --- |
   | アプリケーションの種類 | ウェブ アプリケーション |
   | 名前 | `Memora MCP` |
   | 承認済みの JavaScript 生成元 | 空欄 |
   | 承認済みのリダイレクト URI | 「URIを追加」を押し、端末の該当行から `https://` で始まり `/oauth/google/callback` で終わるURL全体を貼り付けます。 |

   「作成」を押したら、作成完了画面を閉じる前に **クライアントID** と **クライアントシークレット** を控えます。端末は入力待ちのまま、次のFirebase設定へ進みます。対象が「外部」の「テスト中」でテストユーザーを登録する場合は、「対象」→「テストユーザー」→「ユーザーを追加」で照合に使うGoogleアカウントのメールアドレスを保存します。この試作の `openid` と `email` では登録は任意です。「内部」の場合はプロジェクトのGoogle Workspace組織のアカウントを使います。[Google Auth Platformの対象](https://console.cloud.google.com/auth/audience)・[テストユーザーの適用条件](https://support.google.com/cloud/answer/15549945)

3. **同じ待ち時間にFirebase Authenticationを設定します。** Firebaseコンソールで同じプロジェクトを開いて操作します。[Firebaseコンソール](https://console.firebase.google.com/)

   1. 左メニューの「Authentication」→「Sign-in method（ログイン方法）」を開きます。「始める」が表示される場合は押します。「Google」が無効なら、一覧の「Google」または「新しいプロバイダを追加」→「Google」を開き、「有効にする」をオンにします。求められたらプロジェクトのサポートメールを選んで「保存」を押します。一覧でGoogleが有効になったことを確認します。[FirebaseのGoogleログイン設定](https://firebase.google.com/docs/auth/web/google-signin)
   2. 「Authentication」画面の「設定（Settings）」タブを開き、「承認済みドメイン（Authorized domains）」→「ドメインを追加（Add domain）」を押します。ここで使うのは端末の **「Firebase Authenticationの承認済みドメイン」** の行です。ラベルの後ろから `memora-mcp-` で始まり `.run.app` で終わるホスト名をコピーします。上の端末例なら `memora-mcp-123456789012.asia-northeast1.run.app` です。「追加」を押し、同じホスト名が一覧にあれば完了です。[Firebaseの承認済みドメイン設定](https://firebase.google.com/docs/auth/web/email-link-auth)

4. **端末に戻ってクライアントIDを入力します。** 「Google OAuthクライアントIDを入力してください。」の下に、操作2で控えた `.apps.googleusercontent.com` で終わるクライアントIDを貼り付けてEnterを押します。

### 3. 「Google OAuthクライアントのシークレットを入力してください。」で入力する

この表示が出たら、ブラウザーのクライアント作成画面で控えたシークレットを端末に貼り付け、Enterを押します。貼り付けた文字は画面に表示されません。その後は端末でデプロイ完了を待ちます。

再実行時は、ローカル設定が保存済みならクライアントIDの入力待ちが、Secret Managerにシークレットが作成済みならシークレットの入力待ちが省略されます。いま表示されている入力から再開します。

### 4. 端末にデプロイ結果が表示されたら確認する

1. デプロイが完了したら、Cloud Runで対象プロジェクト・リージョンの `memora-mcp` を開きます。「リビジョン」で新しいリビジョンが正常に起動したことを確認します。失敗した場合は端末のエラーを確認し、原因を解消してから同じ `just mcp-setup` を再実行します。[Cloud Runのサービス一覧](https://console.cloud.google.com/run)
2. `services/mcp/cloud-run.<プロジェクトID>.<リージョン>.local.yaml` を開き、下の例のURLを `MEMORA_MCP_ISSUER` の値に置き換えて実行します。1つ目にHTTP 200とOAuthの接続情報、2つ目に認証前の応答としてHTTP 401が返れば、[ChatGPTへの登録](#chatgptへの登録)へ進みます。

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

3. 管理画面に表示されるChatGPTのコールバックURLを、設定ファイルの `MEMORA_CHATGPT_REDIRECT_URI` と照合します。異なる場合は、設定ファイルを画面のURLに合わせ、`just mcp-setup` を再実行してから接続をやり直します。[ChatGPTのOAuthコールバックURL](https://developers.openai.com/plugins/build/auth#redirect-url)
4. Googleログインの画面が表示されたら、Memoraのオンライン版で参照対象のグループを開けるGoogleアカウントを選びます。接続後にツール一覧で `get_dvc_available_points` を確認します。プラグインの詳細画面にインストールのボタンが表示される場合は押します。Web版で新しい会話を開き、入力欄で `@` を入力して `Memora MCP` を選べることを確認します。時間が経って再接続を求められた場合も、同じGoogleアカウントを選びます。[ChatGPTでの接続確認](https://developers.openai.com/plugins/deploy/connect-chatgpt)

## Androidのdotでの照合

1. Androidのdotで「2026年12月のDVCポイントは契約ごとに何ポイント使える？」と尋ねます。所属グループが1件ならそのまま結果が返ります。複数なら表示された候補から「家族」のようにグループ名で答えます。
2. 最初から指定する場合は「家族グループの2026年12月のDVCポイントを契約別に教えて」と尋ねます。名前が一致しない場合は、候補に表示されたグループ名を伝えます。
3. Memoraの年表で対象グループを開き、左端の「DVC」行の鉛筆アイコンを押します。DVCポイント計算画面で同じ年月の「利用可能ポイント」のセルを押します。「利用可能ポイント内訳」でユースイヤー別の残りと期間限定ポイントを契約ごとに合計し、dotの回答と比較します。内訳の合計がセルの値と一致しない年月には使い越しが含まれるため、初回の契約別照合では両者が一致する年月を選びます。検証日・対象年月・一致の有無を記録します。

### 照合までに詰まったとき

| 症状 | 確認すること |
| --- | --- |
| Googleログイン画面に `redirect_uri_mismatch` が出る | Google Auth Platformの「クライアント」で `Memora MCP` を開きます。「承認済みのリダイレクト URI」が端末に表示された `https://…/oauth/google/callback` と完全に一致するか確認します。[GoogleのリダイレクトURI要件](https://developers.google.com/identity/protocols/oauth2/web-server) |
| Googleログイン後にChatGPTに戻れない | ChatGPTの管理画面に表示されたコールバックURLと `MEMORA_CHATGPT_REDIRECT_URI` を照合します。Firebase Authenticationでは、Googleが有効で、Cloud Runのホスト名が承認済みドメインに追加されているか確認します。 |
| 接続できるがグループを参照できない | Googleログインで選んだアカウントでMemoraのオンライン版を開き、対象グループが表示されることを確認します。年表に表示されるグループ名で尋ね直します。 |
| ChatGPTのWeb版ではツールを使えるがdotで呼び出せない | Android側のChatGPTアカウントとワークスペースを確認し、再接続を求められたら同じGoogleアカウントで接続します。dotの回答に実データが返るまで、Androidでの照合結果は未確認として記録します。 |

## MCP接続の更新と取り消し

- 自動更新の導入時は `just mcp-setup` でCloud Runを更新します。セットアップは接続専用のFirestoreデータベース `memora-mcp` を作成し、アプリからのアクセスを拒否するルールを配備します。Cloud Runの書き込み権限はこのデータベース内に限定します。既存のアプリデータベースでは従来の読み取り権限を使います。
- 導入前から利用しているChatGPT接続は、リフレッシュトークンを受け取るために一度接続し直します。導入後のアクセストークンは10分で失効します。接続は作成から365日、または最後の更新から30日間未使用で失効します。失効時刻には更新を拒否し、FirestoreのTTLで接続とハッシュを後から削除します。
- 更新済みのトークンは、後継トークンが未使用で更新から30秒以内の場合に限り、同じ更新結果を返します。保持するハッシュは現在と直前の2個で、更新時に入れ替わります。それより古い世代を含め、再試行の条件から外れた使用済みトークンの再提示を検知すると、接続全体を失効させます。

### 運用者が接続を取り消す

1. [Firestoreのデータ画面](https://console.cloud.google.com/firestore)で対象プロジェクトのデータベース `memora-mcp` を開き、トップレベルの `mcp_connections` を選びます。
2. `userId`（Firebase AuthenticationのUID）、`createdAt`、接続ID（ドキュメントID）を照合して対象を開きます。
3. `revoked` をブール値 `true` にして保存します。すでに `true` なら取り消し済みです。以後、その接続の更新は拒否されます。発行済みアクセストークンは元の期限まで利用でき、取り消しから最大10分で期限が切れます。切り替え前に発行したアクセストークンの有効期間は発行から最大1時間です。

### 導入後の確認

1. ChatGPTで接続し、DVCポイントを照会します。10分を超えてからもう一度照会し、Googleログインを挟まず結果が返ることを確認します。
2. 確認に使った接続を取り消し、アクセストークンの期限後に更新が拒否されることを確認します。
3. 同じGoogleアカウントでChatGPTを再接続し、DVCポイントを照会できることを確認します。

## Cloud Runの更新

1. リポジトリのルートで、`just mcp-deploy` を実行します。設定を変更するときはローカルの設定ファイルを編集し、`just mcp-setup` を再実行します。
2. ツールの入力項目が変更された場合は、デプロイ後にChatGPTのプラグイン一覧で「Memora MCP」の詳細を開き、ツールを更新して新しい会話を始めます。
3. 更新後、[端末にデプロイ結果が表示されたら確認する](#4-端末にデプロイ結果が表示されたら確認する)の手順で新しいリビジョンと接続先を確認し、Androidのdotで照合します。

デプロイ成功後、今回と直前の正常なリビジョンのイメージを残し、Artifact Registryから古い自動タグ付きのMCPイメージを削除します。手動タグ付きのイメージは残します。削除にはCloud Runのリビジョン一覧とArtifact Registryのタグ一覧の取得権限、イメージの削除権限が必要です。削除に失敗した場合は警告が表示され、次回のデプロイ成功時に再試行します。

デプロイ用のjustレシピはリクエストベース課金と最小インスタンス数0を指定します。既存のFirestoreは東京リージョン（`asia-northeast1`）です。

- Cloud Runの無料枠は、Iowa基準の料金換算で月200万リクエスト、180,000 vCPU秒、360,000 GiB秒です。請求先アカウントで集計されます。ChatGPTへの外向き通信は転送先と通信量に応じて見積もります。[Cloud Run料金](https://cloud.google.com/run/pricing)
- Firestoreの無料対象データベースは、1日50,000ドキュメント読み取りまで無料です。1回の照会で対象グループの契約・利用履歴・期間限定ポイントを読み取ります。[Firestore料金](https://cloud.google.com/firestore/pricing)
- Artifact Registryのイメージ保管は、請求先アカウントあたり月0.5 GiBまで無料です。更新時は残したイメージの合計保管量を確認します。[Artifact Registry料金](https://cloud.google.com/artifact-registry/pricing)
