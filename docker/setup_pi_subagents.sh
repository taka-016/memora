#!/usr/bin/env bash
set -euo pipefail

agent_dir=$2
case "$agent_dir" in
  '~') agent_dir=$HOME ;;
  '~/'*) agent_dir="$HOME/${agent_dir:2}" ;;
esac

for directory in extensions/subagent agents; do
  mkdir -p "$agent_dir/$directory"
  for source in "$1/$directory/"*; do
    cp -T --update=none "$source" "$agent_dir/$directory/${source##*/}"
  done
done
