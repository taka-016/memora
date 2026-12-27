#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
source "$ROOT_DIR/scripts/app/build_arguments.sh"
cd "$ROOT_DIR"

action="$1"
shift
validate_memora_build_number_arguments "$@"

case "$action" in
  run) flutter_arguments=(run) ;;
  build) flutter_arguments=(build apk --debug) ;;
  *) echo 'run、buildのいずれかを指定してください。' >&2; exit 1 ;;
esac
build_number="$(dart scripts/firebase/manage_app_release.dart current)"
export MEMORA_BUILD_NUMBER="$build_number"
if [[ "$action" == build ]]; then
  flutter_arguments+=("--build-number=$build_number")
fi
exec flutter "${flutter_arguments[@]}" "$@"
