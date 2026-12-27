#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
source "$ROOT_DIR/scripts/app/build_arguments.sh"
cd "$ROOT_DIR"

validate_memora_build_number_arguments "$@"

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

drive_destination="${MEMORA_RELEASE_DRIVE_DESTINATION:-}"
if [[ -n "$drive_destination" ]]; then
  if [[ "$drive_destination" != ?*:* ]]; then
    echo 'アップロード先は rclone の「リモート名:フォルダ」で指定してください。' >&2
    exit 1
  fi
  if ! command -v rclone >/dev/null; then
    echo 'Google Driveへのアップロードには rclone が必要です。' >&2
    exit 1
  fi
fi

build_number="$(dart scripts/firebase/manage_app_release.dart next)"
export MEMORA_BUILD_NUMBER="$build_number"
echo "ビルド番号: $build_number"

symbols_build_dir="$(mktemp -d)"
trap 'rm -rf -- "$symbols_build_dir"' EXIT

flutter build apk \
  --release \
  --target-platform=android-arm64 \
  "--split-debug-info=$symbols_build_dir" \
  "--build-number=$build_number" "$@"

apk_dir="$ROOT_DIR/build/app/outputs/flutter-apk"
source_apk="$apk_dir/app-release.apk"
target_apk="$apk_dir/memora-${build_name}.apk"

if [ ! -f "$source_apk" ]; then
  echo "ビルド成果物が見つかりません: $source_apk" >&2
  exit 1
fi

source_mapping="$ROOT_DIR/build/app/outputs/mapping/release/mapping.txt"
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
target_mapping="$mapping_dir/memora-${build_name}-${apk_sha256}.mapping.txt"
target_symbols="$symbols_dir/memora-${build_name}-${apk_sha256}.android-arm64.symbols"
mkdir -p "$mapping_dir" "$symbols_dir"
cp -f "$source_mapping" "$target_mapping"
cp -f "$source_symbols" "$target_symbols"
cp -f "$source_apk" "$target_apk"

for previous_apk in "$apk_dir"/memora-*.apk; do
  if [[ ! -f "$previous_apk" || "$previous_apk" == "$target_apk" ]]; then
    continue
  fi
  previous_name="${previous_apk##*/}"
  if [[ "$previous_name" == *-offline.apk ]]; then
    continue
  fi
  if ! previous_sha256="$(sha256sum "$previous_apk" | awk '{print $1}')"; then
    continue
  fi
  if [[ ! -f "$mapping_dir/${previous_name%.apk}-$previous_sha256.mapping.txt" ]]; then
    continue
  fi
  rm -- "$previous_apk"
done

echo "リリースAPKを作成しました: $target_apk"
echo "難読化対応表を保存しました: $target_mapping"
echo "Dartシンボルを保存しました: $target_symbols"

if [[ -n "$drive_destination" ]]; then
  drive_apk="${drive_destination%/}"
  if [[ "$drive_apk" != *: ]]; then
    drive_apk+=/
  fi
  drive_apk+="${target_apk##*/}"
  if ! rclone copyto "$target_apk" "$drive_apk"; then
    echo 'Google Driveへのアップロードに失敗しました。APKはローカルに保存されています。' >&2
    printf 'アップロードを再試行するコマンド: rclone copyto %q %q\n' "$target_apk" "$drive_apk" >&2
    exit 1
  fi
  echo "リリースAPKをアップロードしました: $drive_apk"
fi
