#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
source "$ROOT_DIR/scripts/app/build_arguments.sh"
cd "$ROOT_DIR"

drive_mode=''
case "${1:-}" in
  --drive|--local)
    drive_mode="$1"
    shift
    ;;
esac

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

pick_drive_option() {
  FZF_DEFAULT_OPTS= FZF_DEFAULT_OPTS_FILE= fzf \
    --no-sort --layout=reverse --prompt='絞り込み> ' --header="$1"
}

select_drive_destination() {
  local remote_list remote line path='' folder_list choice
  local -a remotes=() folders options

  remote_list="$(rclone listremotes --long)" || return 1
  while IFS= read -r line; do
    if [[ "$line" =~ ^(.+:)[[:blank:]]+drive$ ]]; then
      remotes+=("${BASH_REMATCH[1]}")
    fi
  done <<< "$remote_list"

  if (( ${#remotes[@]} == 0 )); then
    echo 'Google Driveのリモートがありません。just auth drive で設定してください。' >&2
    return 1
  fi

  remote="${remotes[0]}"
  if (( ${#remotes[@]} > 1 )); then
    remote="$(printf '%s\n' "${remotes[@]}" |
      pick_drive_option 'Google Driveのリモートを選んでください')" || return 1
  fi

  while true; do
    folder_list="$(rclone lsjson --dirs-only -- "$remote$path" |
      jq -r '
        group_by(.Path)[] |
        if length > 1 then
          "同名のフォルダは選べません。区別できる名前に変更してください。\n" | stderr | empty
        else
          .[0].Path | select(contains("\n") | not) | "/" + .
        end
      ')" || return 1
    mapfile -t folders < <(printf '%s' "$folder_list")
    options=('このフォルダを使う' '中止')
    if [[ -n "$path" ]]; then options+=('親フォルダに戻る'); fi

    choice="$(printf '%s\n' "${options[@]}" "${folders[@]}" |
      pick_drive_option "配布先: $remote$path（↑↓ 移動 / Enter 選択 / Esc 中止）")" || return 1
    case "$choice" in
      'このフォルダを使う') printf '%s\n' "$remote$path"; return ;;
      '中止') return 1 ;;
      '親フォルダに戻る')
        if [[ "$path" == */* ]]; then path="${path%/*}"; else path=''; fi
        ;;
      /*) path="${path:+$path/}${choice#/}" ;;
      *) return 1 ;;
    esac
  done
}

drive_config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/rclone"
drive_destination_file="$drive_config_dir/memora-release-destination"
drive_destination=''
if [[ "$drive_mode" == --drive ]]; then
  if ! command -v rclone >/dev/null || ! command -v jq >/dev/null || ! command -v fzf >/dev/null; then
    echo '配布先の選択には rclone、jq、fzf が必要です。' >&2
    exit 1
  fi
  if ! drive_destination="$(select_drive_destination)"; then
    echo '配布先の選択を中止しました。' >&2
    exit 1
  fi
  mkdir -p -- "$drive_config_dir"
  destination_tmp="$(mktemp "$drive_config_dir/.memora-release-destination.XXXXXX")"
  if ! printf '%s\n' "$drive_destination" > "$destination_tmp" ||
    ! mv -f -- "$destination_tmp" "$drive_destination_file"; then
    rm -- "$destination_tmp"
    echo '配布先を保存できませんでした。' >&2
    exit 1
  fi
elif [[ "$drive_mode" != --local ]]; then
  if [[ -v MEMORA_RELEASE_DRIVE_DESTINATION ]]; then
    drive_destination="$MEMORA_RELEASE_DRIVE_DESTINATION"
  elif [[ -f "$drive_destination_file" ]]; then
    drive_destination="$(cat -- "$drive_destination_file")"
  fi
fi

if [[ -n "$drive_destination" ]]; then
  if [[ "$drive_destination" != ?*:* ]]; then
    echo 'アップロード先は rclone の「リモート名:フォルダ」で指定してください。' >&2
    exit 1
  fi
  if ! command -v rclone >/dev/null; then
    echo 'Google Driveへのアップロードには rclone が必要です。' >&2
    exit 1
  fi
  echo "Google Driveの配布先: $drive_destination"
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
