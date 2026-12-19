#!/usr/bin/env bash
set -euo pipefail
source scripts/cloud/common.sh

project="$(cloud_project "$1")"
setup_cloud_project "$project"
enable_apis "$project" cloudfunctions.googleapis.com cloudbuild.googleapis.com \
  run.googleapis.com artifactregistry.googleapis.com eventarc.googleapis.com \
  cloudscheduler.googleapis.com pubsub.googleapis.com firestore.googleapis.com identitytoolkit.googleapis.com \
  iam.googleapis.com cloudresourcemanager.googleapis.com storage.googleapis.com

account="memora-functions@${project}.iam.gserviceaccount.com"
if ! gcloud iam service-accounts describe "$account" --project "$project" >/dev/null 2>&1; then
  gcloud iam service-accounts create memora-functions --project "$project"
fi

grant_role() {
  local delay error
  for delay in 1 2 4 8 16 32 0; do
    if error="$(gcloud projects add-iam-policy-binding "$project" \
      --member "serviceAccount:$account" --role "$1" --condition="$2" 2>&1 >/dev/null)"; then
      return 0
    fi
    if [[ "$error" != *"Service account $account does not exist"* || "$delay" == 0 ]]; then
      echo "$error" >&2
      return 1
    fi
    echo "サービスアカウントの反映を待ち、${delay}秒後に権限付与を再試行します。" >&2
    sleep "$delay"
  done
}

grant_role roles/datastore.user \
  "expression=resource.name == \"projects/$project/databases/(default)\",title=memora-functions-default"
grant_role roles/firebaseauth.admin None
grant_role roles/eventarc.eventReceiver None

just functions-deploy "$project"

for function_name in syncGroupMembership syncMemberAccount syncDeletedGroup; do
  gcloud functions add-invoker-policy-binding "$function_name" \
    --project "$project" --region asia-northeast1 --member "serviceAccount:$account"
done
