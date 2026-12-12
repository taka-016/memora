#!/usr/bin/env bash
set -euo pipefail

project=$1
region=$2
image=$3
package=${image%:*}
tag=${image##*:}

revisions=$(gcloud run revisions list --service memora-mcp --project "$project" --region "$region" --format=json)
previous=$(jq -er --arg image "$image" '
  map(select(any(.status.conditions[]; .type == "Ready" and .status == "True")))
  | sort_by(.metadata.creationTimestamp) | reverse
  | if length < 2 then ""
    elif .[0].spec.containers[0].image == $image then .[1].spec.containers[0].image
    else error("最新のリビジョンを確認できません")
    end
' <<< "$revisions")
[[ -n "$previous" ]] || exit 0

tags=$(gcloud artifacts docker tags list "$package" --format='value(tag.basename(),version.basename())')
# 手動タグや保護対象のタグが同じダイジェストを指す場合は削除しない。
obsolete=$(jq -Rrs --arg current "$tag" --arg previous "$previous" --arg package "$package" '
  split("\n") | map(select(length > 0) | split("\t") | {tag: .[0], digest: .[1]})
  | if any(.tag == $current) and any(($package + ":" + .tag) == $previous or ($package + "@" + .digest) == $previous)
    then group_by(.digest)[]
    else error("保存するイメージを特定できません")
    end
  | select(all(.[];
      (.tag | test("^[0-9]{14}-[0-9a-f]{16}$")) and .tag < $current
      and ($package + ":" + .tag) != $previous and ($package + "@" + .digest) != $previous))
  | .[0].digest | select(test("^sha256:[0-9a-f]{64}$"))
' <<< "$tags")

while read -r digest; do
  [[ -n "$digest" ]] || continue
  gcloud artifacts docker images delete "$package@$digest" --delete-tags --quiet
done <<< "$obsolete"
