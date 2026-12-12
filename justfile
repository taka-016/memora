# run / build / release / checkのモードはonline（既定）またはoffline。
# テスト対象・追加オプションはモードの後ろに指定する。
# 例: just check online test/unit/、just check offline test/integration/
# 全体テストはjust checkを使い、flutter testを直接実行しない。
set shell := ['bash', '-euo', 'pipefail', '-c']
set positional-arguments

alias sm := sync-main
alias sc := setup-cloud

# 利用できるタスクを表示する
default:
  @just --list

# アプリを実行する（online / offline、オンラインはFirestoreの現在の番号を使用）
run mode='online' *args:
  bash scripts/app/run_flutter_app.sh run "$@"

# debug APKをビルドする（online / offline、オンラインはFirestoreの現在の番号を使用）
build mode='online' *args:
  bash scripts/app/run_flutter_app.sh build "$@"

# 出力先: build/app/outputs/flutter-apk/memora-<version>-<mode>.apk
# 難読化対応表: 同フォルダのmappings/memora-<version>-<mode>-<APKのSHA-256>.mapping.txt
# Dartシンボル: 同フォルダのsymbols/memora-<version>-<mode>-<APKのSHA-256>.android-arm64.symbols
# 難読化対応表とDartシンボルは過去の分も残す（sha256sumが必要）
# 保存成功後、同じモードの過去のAPKを削除する
# ARM64向けのrelease APKを作成する（online / offline、オンラインは毎回Firestoreで採番）
release mode='online' *args:
  bash scripts/app/release_android_apk.sh "$@"

# 指定したビルド番号未満を利用停止にする（配布後に実行、0で解除）
require-update number:
  dart scripts/firebase/manage_app_release.dart require-update "$@"

# メンテナンスによる利用停止を切り替える（on / off）
maintenance state:
  dart scripts/firebase/manage_app_release.dart maintenance "$@"

# フォーマット・コード生成・解析・テストを実行する（online / offline）
check mode='online' *args:
  bash scripts/app/check.sh "$@"

# 依存関係を取得する
pub-get:
  flutter pub get

# ビルドキャッシュを消去する
clean:
  flutter clean

# モック・設定などのコードを生成する（例: just generate --delete-conflicting-outputs）
generate *args:
  dart run build_runner build "$@"

# 静的解析を実行する
analyze:
  flutter analyze

# コードを整形する
format:
  dart format .

# アプリとテストのディレクトリ構造を表示する
tree:
  tree lib test

# 開発コンテナを起動する（ホストで実行）
dev-up:
  #!/usr/bin/env bash
  set -euo pipefail
  if [[ ! -f docker/.env ]]; then
    (umask 077; touch docker/.env)
  fi
  bash scripts/dev/generate_ssh_public_key.sh
  docker compose up -d --build --wait --wait-timeout 120 dev
  docker compose exec -T dev bash -c '
    if [[ ! -f /var/lib/memora/setup-complete ]]; then
      bash scripts/dev/setup.sh
    fi
  '

# 開発コンテナを停止する（ホストで実行）
dev-stop:
  docker compose stop dev

# 開発コンテナへ入る（ホストで実行）
dev-shell:
  docker compose exec dev bash

# エミュレータを起動する（開発コンテナで実行）
emulator-up:
  docker compose up -d --wait emulator

# エミュレータを停止する（開発コンテナで実行）
emulator-stop:
  docker compose stop emulator

# 開発環境の起動・SSH・データ保持を検証する（ホストで実行）
test-dev *configs:
  bash scripts/test/dev.sh "$@"

# エミュレータ環境を検証する（開発コンテナで実行、終了時にエミュレータを停止）
test-emulator:
  bash scripts/test/emulator.sh

# Android側のカレンダーウィジェットの予定統合を検証する
test-calendar-widget:
  ./android/gradlew -p android :app:testOnlineDebugUnitTest --console=plain

# リリースAPKのネイティブライブラリがARM64だけであることを検証する（unzipが必要）
test-release-apk +apks:
  bash scripts/test/release_apk_abi.sh "$@"

# configure: 設定生成、api-key: キー更新、project: プロジェクト選択
# rules / indexes: 各デプロイ、sync-indexes: インデックス取得
# gcloud-auth: Google Cloud認証
# Firebase・Google Cloudの設定を行う（引数なし: メニュー、all: 全処理、複数指定可）
setup-cloud *actions:
  bash scripts/cloud/setup.sh "$@"

# SSH鍵を作成する（省略時はssh_keys/memora_ed25519）
ssh-key *args:
  bash scripts/dev/generate_ssh_public_key.sh "$@"

# mainを更新し、追跡先が削除されたローカルブランチを整理する
sync-main:
  #!/usr/bin/env bash
  set -euo pipefail
  git checkout main
  git pull
  git fetch --prune
  LC_ALL=C git for-each-ref \
    --format='%(refname:short) %(upstream:track) %(worktreepath)' refs/heads/ \
    | awk '$2 == "[gone]" && NF == 2 {printf "%s%c", $1, 0}' \
    | xargs -0 -r git branch -d

# GitHub Pagesのブラウザテスト環境を準備する（Node.js・npmが必要、Linuxの依存導入には管理者権限を使用）
setup-pages-tests:
  npm ci --prefix test/integration/pages
  npm exec --prefix test/integration/pages -- playwright install --with-deps --only-shell chromium

# GitHub Pagesの表示・キーボード操作・目次を検証する（初回はsetup-pages-tests）
check-pages:
  npm test --prefix test/integration/pages

# MCPサーバーの依存解決・静的解析・テストを実行する
[working-directory: 'services/mcp']
mcp-check:
  dart pub get --enforce-lockfile
  dart analyze
  dart test

# MCPサーバーのイメージをビルドする
mcp-build image *args:
  docker buildx build --file services/mcp/Dockerfile --tag "$1" "${@:2}" .

# MCPの初回デプロイに必要なGoogle CloudリソースとDocker認証を設定する
mcp-setup project region='asia-northeast1':
  #!/usr/bin/env bash
  set -euo pipefail
  project="$1"
  region="$2"
  service_account="memora-mcp@${project}.iam.gserviceaccount.com"

  gcloud services enable run.googleapis.com artifactregistry.googleapis.com secretmanager.googleapis.com --project "$project"
  if ! gcloud artifacts repositories describe memora-mcp --location "$region" --project "$project" >/dev/null 2>&1; then
    gcloud artifacts repositories create memora-mcp --repository-format docker --location "$region" --project "$project"
  fi
  if ! gcloud iam service-accounts describe "$service_account" --project "$project" >/dev/null 2>&1; then
    gcloud iam service-accounts create memora-mcp --project "$project"
  fi
  gcloud projects add-iam-policy-binding "$project" --member "serviceAccount:$service_account" --role roles/datastore.viewer --condition=None >/dev/null

  if ! gcloud secrets describe memora-mcp-google-client-secret --project "$project" >/dev/null 2>&1; then
    read -rs -p 'Google OAuthクライアントのシークレットを入力してください: ' google_secret
    printf '\n'
    if [[ -z "$google_secret" ]]; then
      echo 'シークレットを入力してください。' >&2
      exit 1
    fi
    printf '%s' "$google_secret" | gcloud secrets create memora-mcp-google-client-secret --data-file=- --replication-policy=automatic --project "$project"
    unset google_secret
  fi
  if ! gcloud secrets describe memora-mcp-signing-key --project "$project" >/dev/null 2>&1; then
    openssl rand -base64 32 | tr -d '\n' | gcloud secrets create memora-mcp-signing-key --data-file=- --replication-policy=automatic --project "$project"
  fi
  for secret in memora-mcp-google-client-secret memora-mcp-signing-key; do
    gcloud secrets add-iam-policy-binding "$secret" --member "serviceAccount:$service_account" --role roles/secretmanager.secretAccessor --condition=None --project "$project" >/dev/null
  done
  gcloud auth configure-docker "${region}-docker.pkg.dev" --quiet

# MCPサーバーをビルドし、Artifact Registryへ登録してCloud Runへデプロイする
mcp-deploy project region='asia-northeast1' *args:
  #!/usr/bin/env bash
  set -euo pipefail
  project="$1"
  region="$2"
  shift 2
  tag="$(date -u +%Y%m%d%H%M%S)-$(openssl rand -hex 8)"
  image="${region}-docker.pkg.dev/${project}/memora-mcp/memora-mcp:${tag}"
  just mcp-build "$image" --platform linux/amd64 --push
  gcloud run deploy memora-mcp --project "$project" --region "$region" --image "$image" --min 0 --cpu-throttling "$@"
