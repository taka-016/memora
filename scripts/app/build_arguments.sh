#!/usr/bin/env bash

validate_memora_build_number_arguments() {
  local argument
  for argument in "$@"; do
    case "$argument" in
      --build-number|--build-number=*)
        echo 'ビルド番号はFirestoreから自動設定するため指定できません。' >&2
        return 1
        ;;
    esac
  done
}
