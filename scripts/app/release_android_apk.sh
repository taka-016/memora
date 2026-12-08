#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
source "$ROOT_DIR/scripts/app/app_mode_arguments.sh"
cd "$ROOT_DIR"

app_mode="$(resolve_memora_app_mode "${1:-}")"
if [ "$#" -gt 0 ]; then
  shift
fi
validate_memora_app_arguments "$@"
validate_memora_build_number_arguments "$app_mode" "$@"

for arg in "$@"; do
  case "$arg" in
    --target-platform|--target-platform=*)
      echo 'リリースAPKの対象CPUはARM64固定のため指定できません。' >&2
      exit 1
      ;;
    --split-debug-info|--split-debug-info=*)
      echo 'Dartシンボルの保存先はリリース手順で指定します。' >&2
      exit 1
      ;;
  esac
done

build_name=''
prev=''
for arg in "$@"; do
  if [ "$prev" = '--build-name' ]; then
    build_name="$arg"
    prev=''
    continue
  fi

  case "$arg" in
    --build-name=*)
      build_name="${arg#--build-name=}"
      ;;
    --build-name)
      prev='--build-name'
      ;;
  esac
done

if [ -z "$build_name" ]; then
  version_line="$(awk '/^version:/ {print $2; exit}' pubspec.yaml)"
  build_name="${version_line%%+*}"
fi

if [ -z "$build_name" ]; then
  echo 'バージョン情報を取得できませんでした。pubspec.yaml または --build-name を確認してください。' >&2
  exit 1
fi

build_arguments=()
while [ "$#" -gt 0 ]; do
  case "$1" in
    --dart-define)
      build_arguments+=("$1")
      shift
      if [ "$#" -gt 0 ]; then
        build_arguments+=("$1")
        shift
      fi
      ;;
    *)
      build_arguments+=("$1")
      shift
      ;;
  esac
done

if [[ "$app_mode" == online ]]; then
  build_number="$(dart scripts/firebase/manage_app_release.dart next)"
  export MEMORA_ONLINE_BUILD_NUMBER="$build_number"
  build_arguments+=("--build-number=$build_number")
  echo "ビルド番号: $build_number"
fi

symbols_build_dir="$(mktemp -d)"
trap 'rm -rf -- "$symbols_build_dir"' EXIT

flutter build apk \
  --release \
  --target-platform=android-arm64 \
  --flavor "$app_mode" \
  "--split-debug-info=$symbols_build_dir" \
  "${build_arguments[@]}" \
  "--dart-define=MEMORA_APP_MODE=$app_mode"

apk_dir="$ROOT_DIR/build/app/outputs/flutter-apk"
source_apk="$apk_dir/app-${app_mode}-release.apk"
target_apk="$apk_dir/memora-${build_name}-${app_mode}.apk"

if [ ! -f "$source_apk" ]; then
  echo "ビルド成果物が見つかりません: $source_apk" >&2
  exit 1
fi

source_mapping="$ROOT_DIR/build/app/outputs/mapping/${app_mode}Release/mapping.txt"
if [ ! -s "$source_mapping" ]; then
  echo "難読化対応表が見つからないか空です: $source_mapping" >&2
  exit 1
fi
source_symbols="$symbols_build_dir/app.android-arm64.symbols"
if [ ! -s "$source_symbols" ]; then
  echo "Dartシンボルが見つからないか空です: $source_symbols" >&2
  exit 1
fi

apk_sha256="$(sha256sum "$source_apk" | awk '{print $1}')"
mapping_dir="$apk_dir/mappings"
symbols_dir="$apk_dir/symbols"
target_mapping="$mapping_dir/memora-${build_name}-${app_mode}-${apk_sha256}.mapping.txt"
target_symbols="$symbols_dir/memora-${build_name}-${app_mode}-${apk_sha256}.android-arm64.symbols"
mkdir -p "$mapping_dir" "$symbols_dir"
cp -f "$source_mapping" "$target_mapping"
cp -f "$source_symbols" "$target_symbols"
cp -f "$source_apk" "$target_apk"

for previous_apk in "$apk_dir"/memora-*-"$app_mode".apk; do
  if [ -f "$previous_apk" ] && [ "$previous_apk" != "$target_apk" ]; then
    rm -- "$previous_apk"
  fi
done

echo "MEMORA_APP_MODE=${app_mode}"
echo "リリースAPKを作成しました: $target_apk"
echo "難読化対応表を保存しました: $target_mapping"
echo "Dartシンボルを保存しました: $target_symbols"
