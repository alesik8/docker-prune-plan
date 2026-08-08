#!/usr/bin/env bash
# plan helpers: config defaults, config loading, and plan formatting

prune_plan_defaults() {
  PRUNE_CONFIRM="ask"
  PRUNE_CONTAINERS="true"
  PRUNE_IMAGES="true"
}

prune_plan_load_config() {
  local file="$1" body
  prune_plan_defaults
  if [ -z "$file" ] || [ ! -f "$file" ]; then
    return 0
  fi
  body="$(tr -d '\r\n' < "$file")"
  case "$body" in
    *'"confirm": "never"'*) PRUNE_CONFIRM="never" ;;
  esac
  case "$body" in
    *'"containers": false'*) PRUNE_CONTAINERS="false" ;;
  esac
  case "$body" in
    *'"images": false'*) PRUNE_IMAGES="false" ;;
  esac
}

prune_plan_clean_ids() {
  # stdin: one id per line; blanks and non hex lines are dropped
  awk 'NF && $1 ~ /^[0-9a-f]+$/ { print $1 }'
}

prune_plan_count() {
  # stdin: ids; prints how many are present
  awk 'NF { n += 1 } END { print n + 0 }'
}

prune_plan_render() {
  # stdin: ids; prints them indented by two spaces
  awk 'NF { printf "  %s\n", $1 }'
}

prune_plan_confirm() {
  # args: item count; returns 0 when removal may go ahead
  local count="$1" reply
  if [ "$count" -eq 0 ]; then
    return 1
  fi
  if [ "${PRUNE_CONFIRM:-ask}" = "never" ]; then
    return 0
  fi
  printf 'remove %s item(s)? [y/N] ' "$count"
  read -r reply || reply=""
  case "$reply" in
    y|Y|yes|YES) return 0 ;;
  esac
  return 1
}
