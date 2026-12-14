#!/usr/bin/env bash
set -euo pipefail
source scripts/cloud/common.sh

project="$(cloud_project "$1")"
npm --prefix services/functions ci
npm --prefix services/functions run build

config="$(mktemp firebase.json.XXXXXX)"
trap 'rm -f -- "$config"' EXIT
if [[ ! -e firebase.json ]]; then echo '{}' > firebase.json; fi
jq -e 'if .functions != null and .functions.source != "services/functions" then
  error("既存のFunctions設定を確認してください。")
else
  .functions.source = "services/functions" | .functions.codebase = "memora"
end' firebase.json > "$config"
mv "$config" firebase.json

firebase deploy --only functions --project "$project"
firebase functions:artifacts:setpolicy --location asia-northeast1 --days 1 --force --project "$project"
