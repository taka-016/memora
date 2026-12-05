#!/usr/bin/env bash
set -euo pipefail

mkdir -p "$2"
cp -R --update=none "$1/." "$2/"
