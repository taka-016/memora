#!/usr/bin/env bash
set -euo pipefail

for directory in extensions/subagent agents; do
  mkdir -p "$2/$directory"
  for source in "$1/$directory/"*; do
    cp -T --update=none "$source" "$2/$directory/${source##*/}"
  done
done
