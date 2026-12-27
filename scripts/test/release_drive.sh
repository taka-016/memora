#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
fixture="$(mktemp -d)"
trap 'rm -rf -- "$fixture"' EXIT
cd "$fixture"

mkdir -p scripts/app bin
cp "$root"/scripts/app/{release_android_apk,build_arguments}.sh scripts/app/
cp "$root/justfile" .
echo 'version: 1.2.3+1' > pubspec.yaml

cat > bin/dart <<'STUB'
#!/usr/bin/env bash
echo 123
STUB

cat > bin/flutter <<'STUB'
#!/usr/bin/env bash
set -eu
for arg in "$@"; do
  case "$arg" in
    --split-debug-info=*)
      echo symbols > "${arg#*=}/app.android-arm64.symbols"
      ;;
  esac
done
mkdir -p build/app/outputs/{flutter-apk,mapping/release}
echo apk > build/app/outputs/flutter-apk/app-release.apk
echo mapping > build/app/outputs/mapping/release/mapping.txt
STUB

cat > bin/rclone <<'STUB'
#!/usr/bin/env bash
set -eu
[[ "$#" == 3 && "$1" == copyto && "$2" == "$PWD/build/app/outputs/flutter-apk/memora-1.2.3.apk" ]]
[[ "$(cat "$2")" == apk && "$3" == 'drive:Memora Releases/memora-1.2.3.apk' ]]
printf 'upload\n' >> upload.log
exit "${UPLOAD_EXIT:-0}"
STUB

chmod +x bin/*
export PATH="$fixture/bin:$PATH"
unset MEMORA_RELEASE_DRIVE_DESTINATION UPLOAD_EXIT

just release
[[ ! -e upload.log ]]

export MEMORA_RELEASE_DRIVE_DESTINATION='drive:Memora Releases/'
just release
if [[ ! -f upload.log || "$(cat upload.log)" != upload ]]; then
  echo 'リリースAPKが指定先にアップロードされませんでした。' >&2
  exit 1
fi

if UPLOAD_EXIT=1 just release; then
  echo 'アップロード失敗時にリリースが成功として扱われました。' >&2
  exit 1
fi
test -s build/app/outputs/flutter-apk/memora-1.2.3.apk
