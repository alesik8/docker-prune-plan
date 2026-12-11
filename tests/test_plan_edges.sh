#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=../lib/prune_plan.sh
. "$repo_root/lib/prune_plan.sh"

check() {
  local label="$1" expected="$2" actual="$3"
  if [ "$expected" = "$actual" ]; then
    printf 'ok   %s\n' "$label"
  else
    printf 'fail %s (want %s, got %s)\n' "$label" "$expected" "$actual"
    exit 1
  fi
}

empty_count="$(printf '' | prune_plan_count)"
check "empty count" "0" "$empty_count"

blank_count="$(printf '\n\n' | prune_plan_count)"
check "blank count" "0" "$blank_count"

PRUNE_CONFIRM="ask"
if prune_plan_confirm 0; then
  check "zero count aborts" "abort" "remove"
else
  check "zero count aborts" "abort" "abort"
fi

PRUNE_CONFIRM="never"
if prune_plan_confirm 0; then
  check "zero count still aborts" "abort" "remove"
else
  check "zero count still aborts" "abort" "abort"
fi
