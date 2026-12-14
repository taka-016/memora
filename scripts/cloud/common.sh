#!/usr/bin/env bash

cloud_project() {
  if [[ ! "$1" =~ ^[a-z][a-z0-9-]*[a-z0-9]$ ]]; then
    echo 'プロジェクトIDを指定してください。' >&2
    return 1
  fi
  echo "$1"
}

enable_apis() {
  local target="$1"
  shift
  gcloud services enable "$@" --project "$target"
}

setup_cloud_project() {
  local target="$1" billing_enabled billing_account
  if [[ -z "$(gcloud auth list --filter=status:ACTIVE --format='value(account)')" ]]; then
    gcloud auth login
  fi

  billing_enabled="$(gcloud billing projects describe "$target" --format='value(billingEnabled)')"
  if [[ "$billing_enabled" == [Tt]rue ]]; then return; fi
  gcloud billing accounts list --filter='open=true'
  printf '利用する請求先IDを入力してください。\n'
  read -r billing_account
  gcloud billing projects link "$target" --billing-account="${billing_account:?請求先IDが必要です。}"
  billing_enabled="$(gcloud billing projects describe "$target" --format='value(billingEnabled)')"
  if [[ "$billing_enabled" != [Tt]rue ]]; then
    echo 'Blazeプランの課金が有効になっていません。反映後に再実行してください。' >&2
    return 1
  fi
}
