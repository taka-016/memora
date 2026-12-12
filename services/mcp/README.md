# Memora MCP

Androidのdotから、指定したグループと年月のDVCポイント利用可能数を契約別に照会する試作です。対象年月は `YYYY-MM` で指定します。

照会できるのは、Memoraでログイン中の本人のメンバーが所属するグループです。

## Cloud Runの初回セットアップ

Google Cloud CLI、Docker Buildx、just、OpenSSLを用意します。MemoraのFirebaseプロジェクトで、Google CloudリソースとIAMを設定できるアカウントを使います。

1. リポジトリのルートで `just mcp-setup <プロジェクトID>` を実行します。ログインや請求先のリンクが必要な場合は案内に従います。請求先アカウントがない場合は、Google Cloudコンソールで作成します。[請求先アカウントの作成](https://cloud.google.com/billing/docs/how-to/create-billing-account)
2. 表示されたURLを使い、Google Auth Platformでウェブアプリ用のOAuthクライアントを作成します。Firebase AuthenticationでGoogleプロバイダを有効にし、表示されたホスト名を承認済みドメインに追加します。OAuthがテスト公開の場合は、照合に使うGoogleアカウントをテストユーザーに追加します。[Google OAuthクライアントの作成](https://developers.google.com/workspace/guides/create-credentials)・[FirebaseのGoogleログイン](https://firebase.google.com/docs/auth/web/google-signin)
3. 対話画面にOAuthクライアントIDとシークレットを入力します。セットアップが設定ファイルとGoogle Cloudのリソースを準備し、初回デプロイまで実行します。

環境変数は `services/mcp/cloud-run.<プロジェクトID>.<リージョン>.local.yaml` に保存します。再実行時は既存の設定ファイルとSecret Managerの値を使います。タイムゾーンなどを変える場合はこのファイルを編集して `just mcp-setup <プロジェクトID>` を再実行します。

## Cloud Runの更新

`just mcp-deploy <プロジェクトID>` を実行します。イメージのビルド・登録・デプロイを一括実行し、Cloud Runに保存された設定を引き継ぎます。東京以外を使う場合は、初回セットアップと更新でプロジェクトIDの後ろに同じリージョンを指定します。

デプロイ用のjustレシピはリクエストベース課金と最小インスタンス数0を指定します。既存のFirestoreは東京リージョン（`asia-northeast1`）です。

- Cloud Runの無料枠は、Iowa基準の料金換算で月200万リクエスト、180,000 vCPU秒、360,000 GiB秒です。請求先アカウントで集計されます。ChatGPTへの外向き通信は転送先と通信量に応じて見積もります。[Cloud Run料金](https://cloud.google.com/run/pricing)
- Firestoreの無料対象データベースは、1日50,000ドキュメント読み取りまで無料です。1回の照会で対象グループの契約・利用履歴・期間限定ポイントを読み取ります。[Firestore料金](https://cloud.google.com/firestore/pricing)
- Artifact Registryのイメージ保管は、請求先アカウントあたり月0.5 GiBまで無料です。更新時は旧タグの保管量も含めて確認します。[Artifact Registry料金](https://cloud.google.com/artifact-registry/pricing)

## Androidのdotでの照合

1. Androidのdotと同じアカウントでChatGPTのWeb版を開き、カスタムMCPに、設定ファイルの `MEMORA_MCP_ISSUER` に `/mcp` を付けたURLを登録します。ChatGPT側のクライアントIDは既定で `memora-mcp` です。コールバックURLの設定は管理画面の値と設定ファイルで合わせ、Memoraで使うGoogleアカウントで接続します。[ChatGPTのカスタムMCP接続手順](https://help.openai.com/en/articles/12584461-connecting-custom-mcp-servers-in-chatgpt)
2. Androidのdotとの会話で、参照権限のあるグループIDと対象年月を指定して、契約別のDVCポイント利用可能数を尋ねます。
3. Memoraで同じグループ・年月を開き、契約名と利用可能数がすべて一致するか確認します。検証日・対象年月・一致の有無を記録します。
