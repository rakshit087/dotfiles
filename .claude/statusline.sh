#!/bin/bash
# Status line: model | dir | 7d usage limit (with reset times)
input=$(cat)

model=$(jq -r '.model.display_name // "?"' <<<"$input")
dir=$(basename "$(jq -r '.workspace.current_dir // .cwd // "."' <<<"$input")")

fmt_limit() { # $1=label $2=json path prefix
  local pct reset
  pct=$(jq -r "$2.used_percentage // empty" <<<"$input")
  reset=$(jq -r "$2.resets_at // empty" <<<"$input")
  [ -z "$pct" ] && { printf '%s: --' "$1"; return; }
  pct=$(printf '%.0f' "$pct")
  local color='\033[32m'
  [ "$pct" -ge 50 ] && color='\033[33m'
  [ "$pct" -ge 80 ] && color='\033[31m'
  local r=""
  [ -n "$reset" ] && r=" ↻$(date -r "${reset%.*}" '+%a %H:%M' 2>/dev/null)"
  printf "%s: ${color}%s%%\033[0m%s" "$1" "$pct" "$r"
}

week=$(fmt_limit "7d" ".rate_limits.seven_day")

printf '\033[36m%s\033[0m | %s | %b' "$model" "$dir" "$week"
