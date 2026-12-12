# Memora MCP

Androidのdotから、指定したグループと年月のDVCポイント利用可能数を契約別に照会する試作です。対象年月は `YYYY-MM` で指定します。

照会できるのは、Memoraでログイン中の本人のメンバーが所属するグループです。

## 前提

- Memoraと同じFirebaseプロジェクトと、MemoraにGoogleでログイン済みのアカウント
- リポジトリ指定のDart SDK、just、Docker Buildx、Google Cloud CLI
- カスタムMCPを登録できるChatGPTのワークスペースとAndroidのdot

## ローカルでの起動と確認

1. リポジトリのルートで `just mcp-check` を実行します。Firestore・Google・FirebaseのHTTP応答を代替したテストで動作を確認できます。
2. 下表の環境変数を設定します。認可メタデータと未認証時の応答だけを確認する場合、設定値にはダミーを使えます。署名鍵には、Base64にした32バイト以上の乱数を指定します。
3. `just mcp-run` を実行します。既定の接続先は `http://127.0.0.1:8080` です。
4. `/.well-known/oauth-authorization-server` をGETし、認可・トークンのURLを確認します。`/mcp` に未認証でPOSTするとHTTP 401と `WWW-Authenticate` が返ります。

| 環境変数 | 設定値 |
| --- | --- |
| `MEMORA_MCP_ISSUER` | Cloud RunのHTTPS URL。末尾のスラッシュを省く。ローカルでは起動先のオリジン |
| `MEMORA_FIREBASE_PROJECT_ID` | MemoraのFirebaseプロジェクトID |
| `MEMORA_FIREBASE_API_KEY` | 同じFirebaseプロジェクトのIdentity Toolkit APIに使うAPIキー |
| `MEMORA_GOOGLE_CLIENT_ID` | Googleログイン用のウェブアプリのOAuthクライアントID |
| `MEMORA_GOOGLE_CLIENT_SECRET` | 上記クライアントのシークレット |
| `MEMORA_MCP_SIGNING_KEY` | Base64にした32バイト以上の乱数 |
| `MEMORA_CHATGPT_CLIENT_ID` | ChatGPTに設定する事前登録OAuthクライアントID |
| `MEMORA_CHATGPT_REDIRECT_URI` | ChatGPTの管理画面に表示されるコールバックURL |

Googleのウェブクライアントに `<MEMORA_MCP_ISSUER>/oauth/google/callback` を登録し、同じプロジェクトのFirebase AuthenticationでGoogleプロバイダを有効にします。Cloud RunではGoogleクライアントのシークレットと署名鍵をSecret Managerから渡します。試作のMCPアクセストークンは1時間で失効し、再認可が必要です。[MCPの認証仕様](https://developers.openai.com/plugins/build/auth)・[Firebase Auth REST API](https://firebase.google.com/docs/reference/rest/auth/)

## Cloud Runでの初回デプロイと更新

1. 請求先アカウントをプロジェクトへリンクし、Cloud Run・Artifact Registry・Secret ManagerのAPIを有効にします。Artifact RegistryにDockerリポジトリを作成し、そのホストへのDocker認証を設定します。
2. Cloud Run専用のサービスアカウントを用意します。Firestoreの `roles/datastore.viewer` と、利用するシークレットへの `roles/secretmanager.secretAccessor` を付与します。[FirestoreのIAMロール](https://cloud.google.com/iam/docs/roles-permissions/firestore)・[Cloud Runでのシークレット設定](https://cloud.google.com/run/docs/configuring/services/secrets)
3. イメージ名を `<リージョン>-docker.pkg.dev/<プロジェクト>/<リポジトリ>/<イメージ>:<タグ>` とし、`just mcp-build <イメージ名> --platform linux/amd64 --load` と `just mcp-push <イメージ名>` を実行します。
4. `just mcp-deploy <プロジェクト> <リージョン> <サービス> <イメージ名>` の後ろに、次の初回デプロイ用の引数を付けます。[Cloud Runのデプロイ引数](https://cloud.google.com/sdk/gcloud/reference/run/deploy)
   - `--service-account=<サービスアカウントのメールアドレス>`
   - `--env-vars-file=<YAMLファイル>`。上表のシークレット以外の環境変数を記載します。
   - `--set-secrets=MEMORA_GOOGLE_CLIENT_SECRET=<シークレット名>:<版>,MEMORA_MCP_SIGNING_KEY=<シークレット名>:<版>`
   - `--no-invoker-iam-check`。ChatGPTからHTTPSで到達できるようにします。`/mcp` はサービス内のOAuthで認証します。
   - 初回はサービスのHTTPS URLが確定してから発行者URLを更新し、GoogleのコールバックURLを登録します。
5. 更新時は新しいタグでビルド・登録・デプロイします。DVCデータの年月はアプリと同じタイムゾーンで解釈するため、Cloud Runには検証対象のAndroid端末と同じ `TZ` を設定します。

デプロイ用のjustレシピはリクエストベース課金と最小インスタンス数0を指定します。既存のFirestoreは東京リージョン（`asia-northeast1`）です。

- Cloud Runの無料枠は、Iowa基準の料金換算で月200万リクエスト、180,000 vCPU秒、360,000 GiB秒です。請求先アカウントで集計されます。ChatGPTへの外向き通信は転送先と通信量に応じて見積もります。[Cloud Run料金](https://cloud.google.com/run/pricing)
- Firestoreの無料対象データベースは、1日50,000ドキュメント読み取りまで無料です。1回の照会で対象グループの契約・利用履歴・期間限定ポイントを読み取ります。[Firestore料金](https://cloud.google.com/firestore/pricing)
- Artifact Registryのイメージ保管は、請求先アカウントあたり月0.5 GiBまで無料です。更新時は旧タグの保管量も含めて確認します。[Artifact Registry料金](https://cloud.google.com/artifact-registry/pricing)

## Androidのdotでの照合

1. Androidのdotと同じアカウントでChatGPTのWeb版を開き、カスタムMCPに `<サービスURL>/mcp` を登録します。OAuthクライアントIDとコールバックURLを上表の設定に合わせ、Memoraで使うGoogleアカウントで接続します。[ChatGPTのカスタムMCP接続手順](https://help.openai.com/en/articles/12584461-connecting-custom-mcp-servers-in-chatgpt)
2. Androidのdotとの会話で、参照権限のあるグループIDと対象年月を指定して、契約別のDVCポイント利用可能数を尋ねます。
3. Memoraで同じグループ・年月を開き、契約名と利用可能数がすべて一致するか確認します。検証日・対象年月・一致の有無を記録します。
