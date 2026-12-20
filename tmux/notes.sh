#!/usr/bin/env bash
# Daily AI notes: one file per repo per work day, ~/notes/ai/<repo>/<YYYY-MM-DD>.md.
# The work day starts at 10:00: until then it still counts as the previous day, so a 01:30 prompt
# lands in yesterday's note. Worktrees share their main repo's note. "Today" is worked out on every
# call, so tmux sessions and nvims that stay open for weeks always write to the right day.
# usage: notes.sh path [dir]          print (and create) today's note for the repo holding dir
#        notes.sh log <dir> <text> [label]   append an entry: a sent prompt (Claude's UserPromptSubmit
#                                            hook), or one kept from the popup (label "not sent")
#        notes.sh capture [pane]      inside the tmux popup (prefix v): an empty entry to type or dictate;
#                                     the pane it came from defaults to the @note_origin prefix v sets
#        notes.sh compose <pane> <file> [title]   edit <file> in nvim, Ctrl+s sends it to <pane>'s Claude
#                                     (tmux/ai-send.sh: command output, CI logs, a failed commit)
set -euo pipefail

day_starts=10 # hour of the day (local time) the work day begins
root=$HOME/notes/ai

work_day() { date -v-"${day_starts}"H "$@" 2>/dev/null || date -d "-$day_starts hours" "$@"; }

repo_of() {
  local common
  if common=$(git -C "$1" rev-parse --path-format=absolute --git-common-dir 2>/dev/null); then
    basename "$(dirname "$common")"
  else
    echo misc
  fi
}

note_path() {
  local repo file
  repo=$(repo_of "$1")
  file=$root/$repo/$(work_day +%F).md
  if [[ ! -f $file ]]; then
    mkdir -p "$(dirname "$file")"
    printf '# %s · %s\n' "$repo" "$(work_day '+%a %d %b')" >"$file"
  fi
  echo "$file"
}

# Name of the tmux session a pane belongs to (its owner's, while the AI pane is hidden in _ai).
tag_of() {
  local pane=${1:-} session owner
  [[ -n $pane ]] || return 0
  session=$(tmux display -p -t "$pane" '#S' 2>/dev/null) || return 0
  if [[ $session == _ai ]] && owner=$(tmux show -pqv -t "$pane" @ai_window) && [[ -n $owner ]]; then
    session=$(tmux display -p -t "$owner" '#S')
  fi
  echo "$session"
}

case ${1:-} in
  path) note_path "${2:-$PWD}" ;;
  log)
    tag=$(tag_of "${TMUX_PANE:-}")
    printf '\n## %s%s%s\n\n%s\n' "$(date +%H:%M)" "${tag:+ · $tag}" "${4:+ · $4}" "$3" >>"$(note_path "$2")"
    ;;
  capture | compose)
    # tmux's own PATH predates zshrc: add pnpm's global bins (vox) and mise's tools (node, for vox).
    export PATH="${PNPM_HOME:-$HOME/Library/pnpm}:$PATH"
    if command -v mise >/dev/null; then eval "$(mise env -s bash 2>/dev/null)"; fi
    if [[ $1 == compose ]]; then
      NOTE_ORIGIN=$2 NOTE_TITLE=${4:-} nvim -c 'lua require("config.notes").compose()' "$3"
      exit 0
    fi
    # A file argument keeps the nvim dashboard away; the entry itself is saved by notes.lua.
    entry=$(mktemp "${TMPDIR:-/tmp}/ai-entry.XXXXXX")
    origin=${2:-$(tmux show -gv @note_origin 2>/dev/null || true)}
    NOTE_ORIGIN=$origin nvim -c 'lua require("config.notes").capture()' "$entry"
    rm -f "$entry"
    ;;
  *) echo "usage: notes.sh path [dir] | log <dir> <text> [label] | capture [pane] | compose <pane> <file> [title]" >&2; exit 1 ;;
esac
