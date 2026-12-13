#!/usr/bin/env bash
set -euo pipefail

project="$1"
region="$2"
connection_database="memora-mcp"
service_account="memora-mcp@${project}.iam.gserviceaccount.com"
config="services/mcp/cloud-run.${project}.${region}.local.yaml"

if [[ -z "$(gcloud auth list --filter=status:ACTIVE --format='value(account)')" ]]; then
  gcloud auth login
fi

billing_enabled="$(gcloud billing projects describe "$project" --format='value(billingEnabled)')"
if [[ "$billing_enabled" != [Tt]rue ]]; then
  gcloud billing accounts list --filter='open=true'
  printf '利用する請求先IDを入力してください。\n'
  read -r billing_account
  gcloud billing projects link "$project" --billing-account="${billing_account:?請求先IDが必要です。}"
fi

if [[ ! -f "$config" ]]; then
  project_number="$(gcloud projects describe "$project" --format='value(projectNumber)')"
  issuer="https://memora-mcp-${project_number}.${region}.run.app"

  printf 'Google Auth Platformでウェブアプリ用のOAuthクライアントを作成してください。\n'
  printf '承認済みのリダイレクトURI: %s/oauth/google/callback\n' "$issuer"
  printf 'Firebase Authenticationの承認済みドメイン: %s\n' "${issuer#https://}"
  printf 'Google OAuthクライアントIDを入力してください。\n'
  read -r google_client_id
  if [[ ! "$google_client_id" =~ ^[a-zA-Z0-9._-]+\.apps\.googleusercontent\.com$ ]]; then
    echo 'ウェブアプリ用のGoogle OAuthクライアントIDを入力してください。' >&2
    exit 1
  fi

  gcloud services enable apikeys.googleapis.com identitytoolkit.googleapis.com --project "$project"
  if ! gcloud services api-keys describe memora-mcp --project "$project" >/dev/null 2>&1; then
    gcloud services api-keys create --key-id=memora-mcp --api-target=service=identitytoolkit.googleapis.com --project "$project" >/dev/null
  fi
  firebase_api_key="$(gcloud services api-keys get-key-string memora-mcp --project "$project" --format='value(keyString)')"

  mkdir -p "$(dirname "$config")"
  temporary_config="$(mktemp "${config}.XXXXXX")"
  trap 'rm -f -- "$temporary_config"' EXIT
  cat > "$temporary_config" <<CONFIG
MEMORA_MCP_ISSUER: "$issuer"
MEMORA_FIREBASE_PROJECT_ID: "$project"
MEMORA_FIREBASE_API_KEY: "${firebase_api_key:?Firebase APIキーを取得できませんでした。}"
MEMORA_GOOGLE_CLIENT_ID: "$google_client_id"
TZ: "Asia/Tokyo"
CONFIG
  mv -- "$temporary_config" "$config"
  trap - EXIT
fi

clients='[]'
if grep -q '^MEMORA_MCP_CLIENTS:' "$config"; then
  clients="$(sed -n 's/^MEMORA_MCP_CLIENTS: //p' "$config" | jq -ec 'fromjson | arrays')"
fi

while true; do
  jq -r '.[] | "\(.clientId)  \(.redirectUri)"' <<< "$clients"
  printf '追加・変更するAI名、削除する場合は -AI名 を入力してください（空欄で確定）。\n'
  read -r name
  if [[ -z "$name" ]]; then
    if [[ "$clients" != '[]' ]]; then break; fi
    echo 'AIを1件以上登録してください。' >&2
    continue
  fi
  if [[ ! "$name" =~ ^-?[a-zA-Z0-9][a-zA-Z0-9-]*$ ]]; then
    echo 'AI名は半角英数字とハイフンで入力してください。' >&2
    continue
  fi
  name="${name,,}"
  id="memora-mcp-${name#-}"
  if [[ "$name" == -* ]]; then
    clients="$(jq -c --arg id "$id" 'map(select(.clientId != $id))' <<< "$clients")"
    continue
  fi
  printf '%s のリダイレクトURIを入力してください。\n' "$id"
  IFS= read -r redirect
  if [[ ! "$redirect" =~ ^https://[a-zA-Z0-9.-]+(:[0-9]+)?([/?][^[:space:]#]*)?$ ]]; then
    echo 'フラグメントのないHTTPSのURLを入力してください。' >&2
    continue
  fi
  clients="$(jq -c --arg id "$id" --arg uri "$redirect" \
    'map(select(.clientId != $id)) + [{clientId: $id, redirectUri: $uri}]' <<< "$clients")"
done

temporary_config="$(mktemp "${config}.XXXXXX")"
trap 'rm -f -- "$temporary_config"' EXIT
sed -E '/^MEMORA_(CHATGPT_CLIENT_ID|CHATGPT_REDIRECT_URI|MCP_CLIENTS):/d' "$config" > "$temporary_config"
printf 'MEMORA_MCP_CLIENTS: %s\n' "$(jq -c 'tojson' <<< "$clients")" >> "$temporary_config"
mv -- "$temporary_config" "$config"
trap - EXIT
gcloud services enable run.googleapis.com artifactregistry.googleapis.com secretmanager.googleapis.com firestore.googleapis.com firebaserules.googleapis.com --project "$project"
if ! gcloud artifacts repositories describe memora-mcp --location "$region" --project "$project" >/dev/null 2>&1; then
  gcloud artifacts repositories create memora-mcp --repository-format docker --location "$region" --project "$project"
fi
if ! gcloud iam service-accounts describe "$service_account" --project "$project" >/dev/null 2>&1; then
  gcloud iam service-accounts create memora-mcp --project "$project"
fi
gcloud projects add-iam-policy-binding "$project" --member "serviceAccount:$service_account" --role roles/datastore.viewer --condition=None >/dev/null

if ! gcloud firestore databases describe --database="$connection_database" --project "$project" >/dev/null 2>&1; then
  gcloud firestore databases create --database="$connection_database" --location="$region" --type=firestore-native --project "$project"
fi
firebase deploy --config services/mcp/firebase.mcp.json --only firestore:rules --project "$project"
gcloud firestore fields ttls update deleteAt --collection-group=mcp_connections --enable-ttl \
  --database="$connection_database" --project "$project"
gcloud projects add-iam-policy-binding "$project" --member "serviceAccount:$service_account" \
  --role roles/datastore.user \
  --condition="expression=resource.name == \"projects/$project/databases/$connection_database\",title=memora-mcp-connections" >/dev/null

if ! gcloud secrets describe memora-mcp-google-client-secret --project "$project" >/dev/null 2>&1; then
  printf 'Google OAuthクライアントのシークレットを入力してください。\n'
  read -rs google_secret
  printf '\n'
  printf '%s' "${google_secret:?シークレットを入力してください。}" |
    gcloud secrets create memora-mcp-google-client-secret --data-file=- --replication-policy=automatic --project "$project"
  unset google_secret
fi
if ! gcloud secrets describe memora-mcp-signing-key --project "$project" >/dev/null 2>&1; then
  openssl rand -base64 32 | tr -d '\n' |
    gcloud secrets create memora-mcp-signing-key --data-file=- --replication-policy=automatic --project "$project"
fi
for secret in memora-mcp-google-client-secret memora-mcp-signing-key; do
  gcloud secrets add-iam-policy-binding "$secret" --member "serviceAccount:$service_account" --role roles/secretmanager.secretAccessor --condition=None --project "$project" >/dev/null
done
secret_version() {
  gcloud secrets versions describe latest --secret="$1" --project "$project" --format='value(name.basename())'
}

google_secret_version="$(secret_version memora-mcp-google-client-secret)"
signing_key_version="$(secret_version memora-mcp-signing-key)"
if [[ ! "$google_secret_version" =~ ^[0-9]+$ || ! "$signing_key_version" =~ ^[0-9]+$ ]]; then
  echo 'シークレットのバージョンを取得できませんでした。' >&2
  exit 1
fi

gcloud auth configure-docker "${region}-docker.pkg.dev" --quiet

just mcp-deploy "$project" "$region" \
  --service-account="$service_account" \
  --env-vars-file="$config" \
  --set-secrets="MEMORA_GOOGLE_CLIENT_SECRET=memora-mcp-google-client-secret:$google_secret_version,MEMORA_MCP_SIGNING_KEY=memora-mcp-signing-key:$signing_key_version" \
  --no-invoker-iam-check
