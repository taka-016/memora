#!/usr/bin/env bash
set -euo pipefail

agent_dir=$2
case "$agent_dir" in
  '~') agent_dir=$HOME ;;
  '~/'*) agent_dir="$HOME/${agent_dir:2}" ;;
  /*) ;;
  *) printf '%s\n' 'Piの初期配置先は絶対パスまたは ~/ から指定してください。' >&2; exit 1 ;;
esac
agent_dir=$(realpath -ms -- "$agent_dir")

shopt -s nullglob dotglob
existing=("$agent_dir/"*)
if (( ${#existing[@]} > 0 )); then
  exit 0
fi

mkdir -p "$agent_dir"
cp -R --update=none -- "$1/." "$agent_dir/"
