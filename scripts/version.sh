#!/usr/bin/env bash
# The version of the game at a commit: the base, days since 2026, minute of the day.
# usage: version.sh [commit]
set -euo pipefail
cd "$(dirname "$0")/.."
at=${1:-HEAD}
minutes=$(( ($(git show -s --format=%ct "$at")-1767225600)/60 ))
base=$(git show "$at:project.godot" | tr -d '\r' | sed -n 's/^config\/version="\(.*\)"$/\1/p')
echo "$base.$((minutes/1440)).$((minutes%1440))"
