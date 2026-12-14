#!/usr/bin/env bash
set -euo pipefail
source scripts/cloud/common.sh

project="$(cloud_project "$1")"
setup_cloud_project "$project"
enable_apis "$project" cloudfunctions.googleapis.com cloudbuild.googleapis.com \
  run.googleapis.com artifactregistry.googleapis.com eventarc.googleapis.com \
  pubsub.googleapis.com firestore.googleapis.com identitytoolkit.googleapis.com \
  iam.googleapis.com cloudresourcemanager.googleapis.com storage.googleapis.com

account="memora-functions@${project}.iam.gserviceaccount.com"
if ! gcloud iam service-accounts describe "$account" --project "$project" >/dev/null 2>&1; then
  gcloud iam service-accounts create memora-functions --project "$project"
fi
gcloud projects add-iam-policy-binding "$project" --member "serviceAccount:$account" \
  --role roles/datastore.user \
  --condition="expression=resource.name == \"projects/$project/databases/(default)\",title=memora-functions-default" >/dev/null
gcloud projects add-iam-policy-binding "$project" --member "serviceAccount:$account" \
  --role roles/firebaseauth.admin --condition=None >/dev/null

just functions-deploy "$project"
