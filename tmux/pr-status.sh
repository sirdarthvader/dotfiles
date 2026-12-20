#!/usr/bin/env bash
# PR and CI state of a project, for the tmux status bar (status-right runs this every status-interval).
# Prints the last known state at once and refreshes it in the background when it is over a minute old.
#   PR #128 ⟳  checks running     PR #128 ✓  all passed     PR #128 ✗  a check failed (prefix F sends it)
#   PR #128    no checks          PR #128 merged / closed     (nothing: default branch, or no PR)
# usage: pr-status.sh <dir>
#        pr-status.sh --refresh <dir>   (internal: look it up now)
#        pr-status.sh --format          (internal: gh pr view's JSON on stdin -> the status text)
set -uo pipefail

here=$(cd "$(dirname "$(readlink "${BASH_SOURCE[0]}" || echo "${BASH_SOURCE[0]}")")" && pwd)
cache_dir=${XDG_CACHE_HOME:-$HOME/.cache}/tmux-pr
max_age=60

format() {
  jq -r '
    ["FAILURE","ERROR","TIMED_OUT","CANCELLED","ACTION_REQUIRED","STARTUP_FAILURE"] as $bad
    | (.statusCheckRollup // []) as $c
    | ([$c[] | (.conclusion // .state // "") | select(. as $x | $bad | index($x))] | length) as $failed
    | ([$c[] | select((.status // "COMPLETED") != "COMPLETED" or .state == "PENDING" or .state == "EXPECTED")] | length) as $running
    | "PR #\(.number)" as $pr
    | (if .state == "MERGED" then "#[fg=#987afb]\($pr) merged"
       elif .state == "CLOSED" then "#[fg=#7081d0]\($pr) closed"
       elif $failed > 0 then "#[fg=#f16c75,bold]\($pr) ✗#[nobold]"
       elif $running > 0 then "#[fg=#f1fc79]\($pr) ⟳"
       elif ($c | length) > 0 then "#[fg=#37f499]\($pr) ✓"
       else "#[fg=#ebfafa]\($pr)" end)
    + (if .isDraft then " draft" else "" end) + " #[fg=#7081d0]│ "
  '
}

refresh() {
  local dir=$1 file=$2 branch default json out=""
  mkdir -p "$cache_dir"
  branch=$(git -C "$dir" branch --show-current 2>/dev/null)
  default=$(git -C "$dir" symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null)
  default=${default#origin/}
  if [[ -n $branch && $branch != "${default:-main}" ]] &&
    json=$("$here/gh-for.sh" "$dir" pr view --json number,state,isDraft,statusCheckRollup 2>/dev/null); then
    out=$(format <<<"$json" 2>/dev/null) || out=""
  fi
  printf '%s' "$out" >"$file.tmp" && mv "$file.tmp" "$file"
  rm -f "$file.pending"
}

if [[ ${1:-} == --format ]]; then
  format
  exit 0
fi

if [[ ${1:-} == --refresh ]]; then
  dir=$2
  refresh "$dir" "$cache_dir/$(tr '/' '%' <<<"$dir")"
  exit 0
fi

dir=${1:-}
[[ -n $dir && -d $dir ]] || exit 0
mkdir -p "$cache_dir"
file=$cache_dir/$(tr '/' '%' <<<"$dir")
[[ -f $file ]] && cat "$file"

age() { echo $(($(date +%s) - $(stat -f %m "$1" 2>/dev/null || echo 0))); }
if [[ ! -f $file || $(age "$file") -ge $max_age ]] && [[ ! -f $file.pending || $(age "$file.pending") -ge 30 ]]; then
  touch "$file.pending"
  nohup "$here/pr-status.sh" --refresh "$dir" >/dev/null 2>&1 &
fi
exit 0
