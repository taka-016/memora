# Memora MCPの運用

## ツール一覧

現在公開しているツールは読み取り専用です。複数のグループに所属している場合は、照会先のグループを指定します。

| ツール | 取得できる情報 |
| --- | --- |
| `get_calendar_events` | 指定期間に重なる予定・旅行・旅程 |
| `get_trip_tasks` | 旅行のタスクと完了状態。旅行IDは `get_calendar_events` で取得できます。締切日（`dueDate`）はUTCの日時で返すため、利用者の表示地域に変換して日付を確認します。 |
| `get_shopping_list` | 購入が必要な品物と数量、購入済み履歴。どちらも品物ごとに初回購入日時、最終購入日時、購入回数を返します。履歴は最大30件ずつ返し、続きは応答の `nextHistoryCursor` を同じグループの `historyCursor` に指定して取得できます。 |
| `get_dvc_available_points` | 指定年月の契約別DVCポイント利用可能数 |
| `get_dvc_point_details` | 指定期間のDVCポイントの契約条件、期間限定ポイント、各月の利用登録と付与元別残高 |

## Cloud Runの初回セットアップ

### 事前準備

1. Memoraアプリが接続しているFirebaseプロジェクトを開きます。歯車の「プロジェクトの設定」→「全般」→「プロジェクト ID」を控えます。「Firestore Database」→「データ」に照合対象のグループとDVCデータがあるプロジェクトを使います。[Firebaseコンソール](https://console.firebase.google.com/)
2. リポジトリのルート（`justfile` があるフォルダ）を端末で開きます。開発コンテナを使う場合は、セットアップ資料の手順に沿ってホストで `just dev-up` → `just dev-shell` を実行します。以下を実行し、必要なコマンドが使えること、Dockerに接続できること、Buildxの `Platforms` に `linux/amd64` があることを確認します。[開発コンテナ](../../setup.md#開発コンテナ)・[Google Cloud CLIの導入](https://docs.cloud.google.com/sdk/docs/install)・[Buildxの対応プラットフォーム](https://docs.docker.com/build/building/multi-platform/)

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

3. 対象プロジェクトでFirebase Authenticationの設定、APIの有効化、Cloud Runへのデプロイ、Firestoreデータベース・ルール・TTLの設定、IAM設定ができるGoogleアカウントを用意します。リポジトリのルートで `just auth gcloud` と `just auth firebase` を実行し、対象プロジェクトにアクセスできるアカウントでそれぞれログインします。SSH接続時は[認証用のSSH設定](../../setup.md#認証用のssh設定)を済ませてください。請求先が未設定なら、プロジェクトと利用する請求先アカウントをリンクできる権限も必要です。[請求先のリンクに必要な権限](https://docs.cloud.google.com/billing/docs/how-to/modify-project)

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

### 3. 接続するAIを登録する

1. 端末でAI名を入力します。半角英数字とハイフンが使えます。英字は小文字に変換され、クライアントIDは `memora-mcp-<AI名>` になります。
2. AI側が指定したリダイレクトURIを入力します。信頼できる接続先のHTTPSのURLを末尾のスラッシュまで正確に入力してください。Googleに登録した `/oauth/google/callback` とは別のURLです。
3. 接続するAIごとに繰り返し、一覧を確認して空欄でEnterを押します。1件以上の登録が必要です。

| AI名の入力例 | クライアントID | リダイレクトURIの例 |
| --- | --- | --- |
| ChatGPT | `memora-mcp-chatgpt` | `https://chatgpt.com/connector_platform_oauth_redirect` |
| Muse | `memora-mcp-muse` | `https://agent.meta.ai/api/hatch/oauth/callback` |

登録一覧はローカル設定の `MEMORA_MCP_CLIENTS` に保存されます。追加・変更・削除には `just mcp-setup` を再実行します。同じAI名でURIを変更でき、`-muse` のように先頭にハイフンを付けると削除できます。確定後のデプロイで反映されます。

**旧設定からの切り替え**では、利用するAIをすべて登録し直します。旧ID `memora-mcp` は使えなくなるため、デプロイ後にAI側も新しいIDで再接続してください。

### 4. 「Google OAuthクライアントのシークレットを入力してください。」で入力する

この表示が出たら、ブラウザーのクライアント作成画面で控えたシークレットを端末に貼り付け、Enterを押します。貼り付けた文字は画面に表示されません。その後は端末でデプロイ完了を待ちます。

再実行時は、ローカル設定が保存済みならGoogle OAuthクライアントIDの入力待ちが、Secret Managerにシークレットが作成済みならシークレットの入力待ちが省略されます。いま表示されている入力から再開します。

### 5. 端末にデプロイ結果が表示されたら確認する

1. デプロイが完了したら、Cloud Runで対象プロジェクト・リージョンの `memora-mcp` を開きます。「リビジョン」で新しいリビジョンが正常に起動したことを確認します。失敗した場合は端末のエラーを確認し、原因を解消してから同じ `just mcp-setup` を再実行します。[Cloud Runのサービス一覧](https://console.cloud.google.com/run)
2. `services/mcp/cloud-run.<プロジェクトID>.<リージョン>.local.yaml` を開き、下の例のURLを `MEMORA_MCP_ISSUER` の値に置き換えて実行します。1つ目にHTTP 200とOAuthの接続情報、2つ目に認証前の応答としてHTTP 401が返れば、[AIからの接続](#aiからの接続)へ進みます。

   ```bash
   memora_mcp_url='https://memora-mcp-<プロジェクト番号>.<リージョン>.run.app'
   curl -i "$memora_mcp_url/.well-known/oauth-protected-resource/mcp"
   curl -i "$memora_mcp_url/mcp"
   ```

## AIからの接続

1. AIの設定でカスタムMCPサーバーを追加します。OAuthの事前登録とPKCE（S256）に対応するクライアントを使います。
2. 以下の値で接続します。リダイレクトURIが登録内容と異なる場合は、[AIの登録](#3-接続するaiを登録する)で修正します。
3. Googleログインで、Memoraアプリで対象グループを開けるアカウントを選びます。[ツール一覧](#ツール一覧)のツールが表示されることを確認します。

| 項目 | 入力する値 |
| --- | --- |
| 名前 | `Memora MCP` |
| 接続先 | 設定ファイルの `MEMORA_MCP_ISSUER` に `/mcp` を付けたURL |
| 認証 | OAuth |
| クライアントID | 登録一覧で該当するAIのID |
| クライアントシークレット | 空欄 |
| スコープ | 読み取り専用は `memora:read`、今後の書き込み機能も使う予定なら `memora:readwrite` |

以前の `dvc:read` で接続している場合は、デプロイ後に上記のスコープで再接続します。AIクライアントが両方のスコープを自動で要求する場合も接続できます。どちらのスコープでも現在のツールを利用できます。

## DVCポイントの動作確認

接続したAIで対象グループと年月のDVCポイントを照会し、MemoraのDVCポイント計算画面で同じ年月の契約別内訳と照合します。使い越しがある月は内訳の合計とセルの値が異なるため、初回の照合では両者が一致する年月を選びます。検証日・対象年月・一致の有無を記録します。

### DVCポイントの利用計画を相談する

接続したAIに「家族グループの2027年1月から6月までのDVCポイントを、契約別の利用登録と有効期限が近い残ポイントも含めて確認して」のように尋ねます。照会結果をアプリのDVCポイント計算画面と確認するときは、同じグループと年月を選びます。

### 接続・照会に失敗したとき

| 症状 | 確認すること |
| --- | --- |
| Googleログイン画面に `redirect_uri_mismatch` が出る | Google Auth Platformの「クライアント」で `Memora MCP` を開きます。「承認済みのリダイレクト URI」が端末に表示された `https://…/oauth/google/callback` と完全に一致するか確認します。[GoogleのリダイレクトURI要件](https://developers.google.com/identity/protocols/oauth2/web-server) |
| Googleログイン後にAIに戻れない | AI側のクライアントIDとコールバックURLを `MEMORA_MCP_CLIENTS` の登録内容と照合します。Firebase Authenticationでは、Googleが有効で、Cloud Runのホスト名が承認済みドメインに追加されているか確認します。 |
| 接続できるがグループを参照できない | Googleログインで選んだアカウントでMemoraアプリを開き、対象グループが表示されることを確認します。年表に表示されるグループ名で尋ね直します。 |

## MCP接続の更新と取り消し

- セットアップは接続専用のFirestoreデータベース `memora-mcp` を作成し、アプリからのアクセスを拒否するルールを配備します。Cloud Runの書き込み権限はこのデータベース内に限定します。既存のアプリデータベースでは従来の読み取り権限を使います。
- アクセストークンは10分で失効します。接続は作成から365日、または最後の更新から30日間未使用で失効します。失効時刻には更新を拒否し、FirestoreのTTLで接続とハッシュを後から削除します。
- 更新済みのトークンは、後継トークンが未使用で更新から30秒以内の場合に限り、同じ更新結果を返します。保持するハッシュは現在と直前の2個で、更新時に入れ替わります。それより古い世代を含め、再試行の条件から外れた使用済みトークンの再提示を検知すると、接続全体を失効させます。

### 運用者が接続を取り消す

1. [Firestoreのデータ画面](https://console.cloud.google.com/firestore)で対象プロジェクトのデータベース `memora-mcp` を開き、トップレベルの `mcp_connections` を選びます。
2. `userId`（Firebase AuthenticationのUID）、`clientId`、`createdAt`、接続ID（ドキュメントID）を照合して対象を開きます。
3. `revoked` をブール値 `true` にして保存します。すでに `true` なら取り消し済みです。以後、その接続の更新は拒否されます。発行済みアクセストークンは元の期限まで利用でき、取り消しから最大10分で期限が切れます。

### 導入後の確認

1. 各AIで接続し、DVCポイントを照会します。10分を超えてからもう一度照会し、Googleログインを挟まず結果が返ることを確認します。
2. 確認に使った接続を取り消し、アクセストークンの期限後に更新が拒否されることを確認します。
3. 同じGoogleアカウントで対象のAIを再接続し、DVCポイントを照会できることを確認します。

## Cloud Runの更新

1. リポジトリのルートで `just auth gcloud` を実行し、対象プロジェクトにデプロイできるGoogleアカウントでログインします。その後 `just mcp-deploy` を実行します。デプロイ時に対象リージョンのDocker認証が設定されます。MCPの設定を変更するときは `just mcp-setup` を再実行します。
2. ツールが追加された場合や入力項目が変更された場合は、デプロイ後に各AIでツール一覧を更新します。
3. 更新後、[端末にデプロイ結果が表示されたら確認する](#5-端末にデプロイ結果が表示されたら確認する)の手順で新しいリビジョンと接続先を確認し、各AIの回答をMemoraのDVCポイントと照合します。

デプロイ成功後、今回と直前の正常なリビジョンのイメージを残し、Artifact Registryから古い自動タグ付きのMCPイメージを削除します。手動タグ付きのイメージは残します。削除にはCloud Runのリビジョン一覧とArtifact Registryのタグ一覧の取得権限、イメージの削除権限が必要です。削除に失敗した場合は警告が表示され、次回のデプロイ成功時に再試行します。

デプロイ用のjustレシピはリクエストベース課金と最小インスタンス数0を指定します。既存のFirestoreは東京リージョン（`asia-northeast1`）です。

- Cloud Runの無料枠は、Iowa基準の料金換算で月200万リクエスト、180,000 vCPU秒、360,000 GiB秒です。請求先アカウントで集計されます。AIへの外向き通信は転送先と通信量に応じて見積もります。[Cloud Run料金](https://cloud.google.com/run/pricing)
- Firestoreの無料対象データベースは、1日50,000ドキュメント読み取りまで無料です。1回の照会で対象グループの契約・利用履歴・期間限定ポイントを読み取ります。[Firestore料金](https://cloud.google.com/firestore/pricing)
- Artifact Registryのイメージ保管は、請求先アカウントあたり月0.5 GiBまで無料です。更新時は残したイメージの合計保管量を確認します。[Artifact Registry料金](https://cloud.google.com/artifact-registry/pricing)

## 予定・旅行・旅程を照会する

1. 接続したAIに「家族グループの2027年2月1日から2月28日までの予定・旅行・旅程を、Asia/Tokyoで確認して」のように尋ねます。開始日と終了日は両方含みます。表示地域には端末と同じIANA名を指定します。所属グループが1つなら名前を省略できます。
2. 同じアカウント、グループ、表示地域でアプリのカレンダーと照合します。アプリに表示されるMemoraの予定・旅行・旅程を重複なく取得できます。種別ごとに取得結果が返るので、取得に失敗した種別を確認できます。
3. DVCポイントの利用を計画するときは、「2月にかかる旅行の宿泊分を、各月のDVCポイントと照らして」のように尋ねます。たとえば1月31日から2月2日までの旅行は2月だけの照会でも全期間が返るため、AIは1月と2月の宿泊分をDVCポイント照会と組み合わせられます。
