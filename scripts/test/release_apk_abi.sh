#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -eq 0 ]; then
  echo '検証するリリースAPKのパスを指定してください。' >&2
  exit 1
fi

for apk in "$@"; do
  abis="$(unzip -Z1 "$apk" | awk -F/ '$1 == "lib" && $3 ~ /\.so$/ {print $2}' | sort -u)"
  if [ "$abis" != 'arm64-v8a' ]; then
    echo "$apk: ネイティブライブラリのABIがARM64だけではありません: $abis" >&2
    exit 1
  fi
  echo "$apk: ARM64のみであることを確認しました。"
done
