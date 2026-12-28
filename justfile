# テスト対象・追加オプションはコマンドの後ろに指定する（例: just check test/unit/）。
# 全体テストはjust checkを使い、flutter testを直接実行しない。
set shell := ['bash', '-euo', 'pipefail', '-c']
set positional-arguments

alias sm := sync-main
alias sc := setup-cloud

# 利用できるタスクを表示する
default:
  @just --list

# アプリを実行する（Firestoreの現在のビルド番号を使用）
run *args:
  bash scripts/app/run_flutter_app.sh run "$@"

# debug APKをビルドする（Firestoreの現在のビルド番号を使用）
build *args:
  bash scripts/app/run_flutter_app.sh build "$@"

# 出力先: build/app/outputs/flutter-apk/memora-<version>.apk
# 難読化対応表: 同フォルダのmappings/memora-<version>-<APKのSHA-256>.mapping.txt
# Dartシンボル: 同フォルダのsymbols/memora-<version>-<APKのSHA-256>.android-arm64.symbols
# 難読化対応表とDartシンボルは過去の分も残す（sha256sumが必要）
# 保存成功後、対応表で確認できる過去の配布用APKを削除する
# ARM64向けのrelease APKを作成する（先頭に --drive: 配布先を選択、--local: ローカル保存のみ）
# 配布先が未設定なら選択画面を開き、設定済みならその配布先にアップロードする
# ビルド番号は毎回Firestoreで採番
release *args:
  bash scripts/app/release_android_apk.sh "$@"

# 指定したビルド番号未満を利用停止にする（配布後に実行、0で解除）
require-update number:
  dart scripts/firebase/manage_app_release.dart require-update "$@"

# メンテナンスによる利用停止を切り替える（on / off）
maintenance state:
  dart scripts/firebase/manage_app_release.dart maintenance "$@"

# フォーマット・コード生成・解析・テストを実行する
check *args:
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
  ./android/gradlew -p android :app:testDebugUnitTest --console=plain

# リリースAPKのネイティブライブラリがARM64だけであることを検証する（unzipが必要）
test-release-apk +apks:
  bash scripts/test/release_apk_abi.sh "$@"

# 開発用CLIを認証する（引数なし: メニュー、drive / gcloud / firebase / codex）
auth service='':
  #!/usr/bin/env bash
  set -euo pipefail
  service="$1"
  if [[ -z "$service" ]]; then
    echo '認証するサービスを選択してください。'
    echo '1: Google Drive'
    echo '2: Google Cloud CLI'
    echo '3: Firebase CLI'
    echo '4: Codex CLI'
    read -r service
  fi
  case "$service" in
    1|drive) rclone config ;;
    2|gcloud) bash scripts/cloud/setup.sh gcloud-auth ;;
    3|firebase) bash scripts/cloud/setup.sh firebase-auth ;;
    4|codex) codex login ;;
    *) printf '不明なサービスです: %s（drive / gcloud / firebase / codex）\n' "$service" >&2; exit 1 ;;
  esac

# configure: 設定生成、api-key: キー更新、project: プロジェクト選択
# rules / indexes: 各デプロイ、sync-indexes: インデックス取得
# gcloud-auth / firebase-auth: 各CLIの認証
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

# MCPの設定と接続するAIを対話で登録・更新してデプロイする
mcp-setup project='' region='asia-northeast1':
  #!/usr/bin/env bash
  set -euo pipefail
  read -r project region < <(just _mcp-target "$1" "$2")
  bash scripts/cloud/setup_mcp.sh "$project" "$region"

# MCPサーバーをビルドし、Cloud Runへのデプロイ成功後に古いイメージを削除する
mcp-deploy project='' region='asia-northeast1' *args:
  #!/usr/bin/env bash
  set -euo pipefail
  read -r project region < <(just _mcp-target "$1" "$2")
  shift 2
  tag="$(date -u +%Y%m%d%H%M%S)-$(openssl rand -hex 8)"
  image="${region}-docker.pkg.dev/${project}/memora-mcp/memora-mcp:${tag}"
  gcloud auth configure-docker "${region}-docker.pkg.dev" --quiet
  just mcp-build "$image" --platform linux/amd64 --push
  gcloud run deploy memora-mcp --project "$project" --region "$region" --image "$image" --min 0 --cpu-throttling "$@"
  bash scripts/cloud/cleanup_mcp_images.sh "$project" "$region" "$image" || echo "デプロイは成功しましたが、古いイメージの削除を完了できませんでした。" >&2

_mcp-target project region:
  #!/usr/bin/env bash
  set -euo pipefail
  if [[ -n "$1" ]]; then
    echo "$1 $2"
    exit 0
  fi
  shopt -s nullglob
  configs=(services/mcp/cloud-run.*.local.yaml)
  if (( ${#configs[@]} == 0 )); then
    echo '初回は just mcp-setup <プロジェクトID> [リージョン] を実行してください。' >&2
    exit 1
  fi
  if (( ${#configs[@]} > 1 )); then
    echo '設定が複数あります。プロジェクトIDとリージョンを指定してください。' >&2
    exit 1
  fi
  config="${configs[0]}"
  if [[ ! -f "$config" || ! ${config##*/} =~ ^cloud-run\.([a-z0-9-]+)\.([a-z0-9-]+)\.local\.yaml$ ]]; then
    echo '設定ファイル名からプロジェクトIDとリージョンを取得できません。' >&2
    exit 1
  fi
  echo "${BASH_REMATCH[1]} ${BASH_REMATCH[2]}"

# Blazeの課金とAPI・実行権限を設定し、東京にFunctionsをデプロイする
functions-setup project:
  bash scripts/cloud/setup_functions.sh "$1"

# Functionsだけをビルド・デプロイし、東京のFunctions用イメージを1日で自動削除する
functions-deploy project:
  bash scripts/cloud/deploy_functions.sh "$1"
