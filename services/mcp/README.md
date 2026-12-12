# Memora MCP

Androidのdotから、指定したグループと年月のDVCポイント利用可能数を契約別に照会する試作です。対象年月は `YYYY-MM` で指定します。

照会できるのは、Memoraでログイン中の本人のメンバーが所属するグループです。

## Cloud Runの初回セットアップ

必要なツールは、Google Cloud CLI、Docker Buildx、just、OpenSSLです。Memoraが使用しているFirebaseプロジェクトで作業し、Google Cloudのリソース作成とIAM設定ができるアカウントを使います。

1. `MCP_PROJECT` にMemoraのプロジェクトIDを設定し、`gcloud auth login` で認証します。請求先が未設定なら、`gcloud billing accounts list` で既存の請求先IDを確認し、`gcloud billing projects link <プロジェクトID> --billing-account=<請求先ID>` でリンクします。請求先アカウントの新規作成はGoogle Cloudコンソールで行います。[請求先の作成](https://cloud.google.com/billing/docs/how-to/create-billing-account)・[プロジェクトへのリンク](https://cloud.google.com/sdk/gcloud/reference/billing/projects/link)
2. `gcloud projects describe <プロジェクトID> --format='value(projectNumber)'` でプロジェクト番号を確認します。東京リージョンのサービスURLは `https://memora-mcp-<プロジェクト番号>.asia-northeast1.run.app` です。[Cloud RunのURL](https://cloud.google.com/run/docs/custom-urls)
3. Google Auth Platformでウェブアプリ用のOAuthクライアントを作り、`<サービスURL>/oauth/google/callback` を承認済みのリダイレクトURIに追加します。OAuthの公開ステータスがテストの場合は、照合に使うGoogleアカウントをテストユーザーに追加します。Firebase AuthenticationでGoogleプロバイダを有効にし、承認済みドメインにCloud Runのホスト名を追加します。同じFirebaseプロジェクトのIdentity Toolkit APIを利用できるAPIキーを用意します。[Google OAuthクライアントの作成](https://developers.google.com/workspace/guides/create-credentials)・[FirebaseのGoogleログイン](https://firebase.google.com/docs/auth/web/google-signin)

   MCP専用のAPIキーをCLIで作る場合は、API Keys APIを有効にし、Identity Toolkit APIに限定したキーを作ります。既存のキーを利用できる場合はこの作業を省けます。[キーの作成](https://cloud.google.com/sdk/gcloud/reference/services/api-keys/create)・[キー文字列の取得](https://cloud.google.com/sdk/gcloud/reference/services/api-keys/get-key-string)

   ```bash
   gcloud services enable apikeys.googleapis.com --project "$MCP_PROJECT"
   gcloud services api-keys create --project "$MCP_PROJECT" \
     --key-id=memora-mcp --api-target=service=identitytoolkit.googleapis.com
   gcloud services api-keys get-key-string memora-mcp \
     --project "$MCP_PROJECT" --format='value(keyString)'
   ```

4. リポジトリのルートで `just mcp-setup <プロジェクトID>` を実行し、Google OAuthクライアントのシークレットを入力します。レシピがCloud Run用のAPI、イメージの登録先、サービスアカウント、Secret Manager、Docker認証を設定します。既存のシークレットは再利用します。
5. 次の値で環境変数のYAMLファイルを用意します。GoogleクライアントのシークレットとMCPの署名鍵は、手順4で作成したSecret Managerのシークレットを使います。

   | 環境変数 | 設定値 |
   | --- | --- |
   | `MEMORA_MCP_ISSUER` | 手順2のサービスURL。末尾のスラッシュを省く |
   | `MEMORA_FIREBASE_PROJECT_ID` | MemoraのFirebaseプロジェクトID |
   | `MEMORA_FIREBASE_API_KEY` | 手順3で用意したFirebase APIキー |
   | `MEMORA_GOOGLE_CLIENT_ID` | 手順3のGoogle OAuthクライアントID |
   | `MEMORA_CHATGPT_CLIENT_ID` | ChatGPTの接続設定に入力するクライアントID。例は `memora-mcp` |
   | `MEMORA_CHATGPT_REDIRECT_URI` | ChatGPTのコールバックURL。発行者識別に対応する接続では `https://chatgpt.com/connector_platform_oauth_redirect` |
   | `TZ` | 照合するAndroid端末のタイムゾーン。日本の場合は `Asia/Tokyo` |

6. 初回はサービスアカウントと設定を指定してデプロイします。ChatGPTはサービスのHTTPS URLに接続し、MCPではOAuthを使って認証します。[Cloud Runのデプロイ引数](https://cloud.google.com/sdk/gcloud/reference/run/deploy)・[MCPの認証仕様](https://developers.openai.com/plugins/build/auth)

   ```bash
   just mcp-deploy "$MCP_PROJECT" asia-northeast1 \
     --service-account="memora-mcp@${MCP_PROJECT}.iam.gserviceaccount.com" \
     --env-vars-file="$MCP_ENV_FILE" \
     --set-secrets=MEMORA_GOOGLE_CLIENT_SECRET=memora-mcp-google-client-secret:1,MEMORA_MCP_SIGNING_KEY=memora-mcp-signing-key:1 \
     --no-invoker-iam-check
   ```

   `MCP_ENV_FILE` に手順5のYAMLファイルのパスを設定してください。既存のシークレットを使う場合は、利用するバージョンを指定します。

## Cloud Runの更新

`just mcp-deploy <プロジェクトID>` を実行します。イメージのビルド、Artifact Registryへの登録、Cloud Runへの更新を順に実行します。Cloud Runに保存してある環境変数、シークレット、サービスアカウントを引き継ぎます。東京以外へデプロイした場合は、初回セットアップと更新でプロジェクトIDの後に同じリージョンを指定します。

デプロイ用のjustレシピはリクエストベース課金と最小インスタンス数0を指定します。既存のFirestoreは東京リージョン（`asia-northeast1`）です。

- Cloud Runの無料枠は、Iowa基準の料金換算で月200万リクエスト、180,000 vCPU秒、360,000 GiB秒です。請求先アカウントで集計されます。ChatGPTへの外向き通信は転送先と通信量に応じて見積もります。[Cloud Run料金](https://cloud.google.com/run/pricing)
- Firestoreの無料対象データベースは、1日50,000ドキュメント読み取りまで無料です。1回の照会で対象グループの契約・利用履歴・期間限定ポイントを読み取ります。[Firestore料金](https://cloud.google.com/firestore/pricing)
- Artifact Registryのイメージ保管は、請求先アカウントあたり月0.5 GiBまで無料です。更新時は旧タグの保管量も含めて確認します。[Artifact Registry料金](https://cloud.google.com/artifact-registry/pricing)

## Androidのdotでの照合

1. Androidのdotと同じアカウントでChatGPTのWeb版を開き、カスタムMCPに `<サービスURL>/mcp` を登録します。OAuthクライアントIDとコールバックURLを上表の設定に合わせ、Memoraで使うGoogleアカウントで接続します。[ChatGPTのカスタムMCP接続手順](https://help.openai.com/en/articles/12584461-connecting-custom-mcp-servers-in-chatgpt)
2. Androidのdotとの会話で、参照権限のあるグループIDと対象年月を指定して、契約別のDVCポイント利用可能数を尋ねます。
3. Memoraで同じグループ・年月を開き、契約名と利用可能数がすべて一致するか確認します。検証日・対象年月・一致の有無を記録します。
