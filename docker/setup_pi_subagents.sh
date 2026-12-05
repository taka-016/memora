#!/usr/bin/env bash
set -euo pipefail

agent_dir=$2
case "$agent_dir" in
  '~') agent_dir=$HOME ;;
  '~/'*) agent_dir=$(realpath -ms -- "$HOME/${agent_dir:2}") ;;
  /*) ;;
  *) printf '%s\n' 'Piの初期配置先は絶対パスまたは ~/ から指定してください。' >&2; exit 1 ;;
esac

copy_defaults() {
  local source_dir=$1 target_dir=$2 source
  mkdir -p "$target_dir"
  for source in "$source_dir/"*; do
    cp -T --update=none "$source" "$target_dir/${source##*/}"
  done
}

if [[ -e "$agent_dir/settings.json" || -L "$agent_dir/settings.json" ]]; then
  exit 0
fi

shopt -s nullglob
agent_definitions=("$agent_dir/agents/"*.md)
shopt -u nullglob
if (( ${#agent_definitions[@]} == 0 )); then
  copy_defaults "$1/agents" "$agent_dir/agents"
fi

for entry in extensions/subagent{.ts,.js,/index.js,/package.json}; do
  if [[ -e "$agent_dir/$entry" || -L "$agent_dir/$entry" ]]; then
    exit 0
  fi
done
copy_defaults "$1/extensions/subagent" "$agent_dir/extensions/subagent"
