#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=../lib/prune_plan.sh
. "$repo_root/lib/prune_plan.sh"

failures=0

check() {
  local label="$1" expected="$2" actual="$3"
  if [ "$expected" = "$actual" ]; then
    printf 'ok   %s\n' "$label"
  else
    printf 'fail %s (want %s, got %s)\n' "$label" "$expected" "$actual"
    failures=$((failures + 1))
  fi
}

test_defaults() {
  prune_plan_defaults
  check "default confirm" "ask" "$PRUNE_CONFIRM"
  check "default images" "true" "$PRUNE_IMAGES"
}

test_config_never() {
  local tmp
  tmp="$(mktemp)"
  printf '{\n  "confirm": "never",\n  "containers": false\n}\n' > "$tmp"
  prune_plan_load_config "$tmp"
  check "confirm never" "never" "$PRUNE_CONFIRM"
  check "containers off" "false" "$PRUNE_CONTAINERS"
  check "images stays on" "true" "$PRUNE_IMAGES"
  rm -f "$tmp"
}

test_missing_config() {
  prune_plan_load_config "$repo_root/tests/does-not-exist.json"
  check "missing config falls back" "ask" "$PRUNE_CONFIRM"
}

test_clean_ids() {
  local raw got
  raw=$'3f2a91c4d0b1\n\nnot-an-id\n8c1de77a4e02\n'
  got="$(printf '%s\n' "$raw" | prune_plan_clean_ids | tr '\n' ' ')"
  check "clean ids" "3f2a91c4d0b1 8c1de77a4e02 " "$got"
}

test_count_and_render() {
  local ids count rendered
  ids=$'aa11\nbb22\n'
  count="$(printf '%s\n' "$ids" | prune_plan_count)"
  rendered="$(printf '%s\n' "$ids" | prune_plan_render | tr '\n' '|')"
  check "count" "2" "$count"
  check "render" "  aa11|  bb22|" "$rendered"
}

test_confirm_never() {
  PRUNE_CONFIRM="never"
  if prune_plan_confirm 2; then
    check "confirm never" "yes" "yes"
  else
    check "confirm never" "yes" "no"
  fi
}

test_help() {
  local out
  out="$("$repo_root/bin/docker-prune" --help)"
  case "$out" in
    usage:*) check "help text" "yes" "yes" ;;
    *) check "help text" "yes" "no" ;;
  esac
}

test_defaults
test_config_never
test_missing_config
test_clean_ids
test_count_and_render
test_confirm_never
test_help

if [ "$failures" -ne 0 ]; then
  printf '%s check(s) failed\n' "$failures"
  exit 1
fi
printf 'all checks passed\n'
