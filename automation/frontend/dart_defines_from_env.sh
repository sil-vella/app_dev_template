#!/usr/bin/env bash
# Emit one --dart-define=KEY=value per line from a dotenv-style file.
# Sourced by automation/frontend/*.sh; defines build_dart_defines_from_env.
#
# Usage:
#   source "$SCRIPT_DIR/dart_defines_from_env.sh"
#   while IFS= read -r line; do ... done < <(build_dart_defines_from_env "$ENV_FILE")

_unquote_env_value() {
  local v="$1"
  local len=${#v}
  if (( len >= 2 )); then
    local first="${v:0:1}"
    local last="${v:len-1:1}"
    if [[ "$first" == '"' && "$last" == '"' ]]; then
      v="${v:1:len-2}"
      v="${v//\\\"/\"}"
      printf '%s' "$v"
      return
    fi
    if [[ "$first" == "'" && "$last" == "'" ]]; then
      printf '%s' "${v:1:len-2}"
      return
    fi
  fi
  printf '%s' "$v"
}

build_dart_defines_from_env() {
  local env_file="${1:-}"
  [[ -n "$env_file" && -f "$env_file" ]] || return 0

  while IFS= read -r raw || [[ -n "$raw" ]]; do
    [[ "$raw" =~ ^[[:space:]]*# ]] && continue
    [[ -z "${raw//[[:space:]]/}" ]] && continue

    local line="$raw"
    line="${line#"${line%%[![:space:]]*}"}"
    if [[ "$line" == export\ * ]]; then
      line="${line#export }"
      line="${line#"${line%%[![:space:]]*}"}"
    fi

    if [[ ! "$line" =~ ^([A-Za-z_][A-Za-z0-9_]*)=(.*)$ ]]; then
      continue
    fi
    local key="${BASH_REMATCH[1]}"
    local val="${BASH_REMATCH[2]}"
    if [[ "$key" =~ ^(API_URL|WS_URL)$ ]]; then
      continue
    fi

    val="$(_unquote_env_value "$val")"
    [[ -z "$val" ]] && continue

    printf '%s\n' "--dart-define=${key}=${val}"
  done < "$env_file"
}
