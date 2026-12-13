#!/usr/bin/env bash
set -euo pipefail

project=$1
region=$2
image=$3
package=${image%:*}
tag=${image##*:}

revisions=$(gcloud run revisions list --service memora-mcp --project "$project" --region "$region" --format=json)
images=$(jq -ec '
  map(select(any(.status.conditions[]; .type == "Ready" and .status == "True")))
  | sort_by(.metadata.creationTimestamp) | reverse
  | .[:2] | map(.spec.containers[0].image)
' <<< "$revisions")
[[ $(jq length <<< "$images") == 2 ]] || exit 0

tags=$(gcloud artifacts docker tags list "$package" --format='value(tag.basename(),version.basename())')
# 手動タグや保護対象のタグが同じダイジェストを指す場合は削除しない。
obsolete=$(jq -Rrs --arg current "$tag" --argjson images "$images" --arg package "$package" '
  def matchesImage($image):
    ($package + ":" + .tag) == $image or ($package + "@" + .digest) == $image;
  split("\n") | map(select(length > 0) | split("\t") | {tag: .[0], digest: .[1]})
  | if any(.tag == $current and matchesImage($images[0])) and any(matchesImage($images[1]))
    then group_by(.digest)[]
    else error("保存するイメージを特定できません")
    end
  | select(all(.[];
      (.tag | test("^[0-9]{14}-[0-9a-f]{16}$")) and .tag < $current
      and (matchesImage($images[1]) | not)))
  | .[0].digest | select(test("^sha256:[0-9a-f]{64}$"))
' <<< "$tags")

while read -r digest; do
  [[ -n "$digest" ]] || continue
  gcloud artifacts docker images delete "$package@$digest" --delete-tags --quiet
done <<< "$obsolete"
