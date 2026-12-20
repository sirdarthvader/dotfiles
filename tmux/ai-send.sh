#!/usr/bin/env bash
# Send things to this project's Claude without copy-paste. Each one opens an editor showing exactly
# what goes: line 1 is for your own words (type, or Ctrl+d to dictate), Ctrl+s sends, Esc q cancels.
# It goes to the Claude of this window, else of another window in this session; with none, Claude
# opens beside nvim in the session's first window.
# usage: ai-send.sh output <pane> <client>   prefix y: the last command in <pane> and what it printed
#        ai-send.sh ci <pane> <client>       prefix F: the failing checks of this session's PR, with logs
#        ai-send.sh hooks                    lazygit Ctrl+y: run the pre-commit hook, send what fails
#        ai-send.sh file <file> <title>      any text (ai-commit.sh: a commit a hook stopped)
#        ai-send.sh home <pane>              print a pane in the window whose Claude gets the text
set -euo pipefail

here=$(cd "$(dirname "$(readlink "${BASH_SOURCE[0]}" || echo "${BASH_SOURCE[0]}")")" && pwd)
bad='["FAILURE","ERROR","TIMED_OUT","CANCELLED","ACTION_REQUIRED","STARTUP_FAILURE"]'

alive() { [[ -n $1 && -n $(tmux display -p -t "$1" '#{pane_id}' 2>/dev/null) ]]; }

home() {
  local pane=$1 owner session w
  owner=$(tmux show -pqv -t "$pane" @ai_window)
  if [[ -n $owner ]] && alive "$owner"; then # <pane> is a Claude pane: its own window
    tmux display -p -t "$owner" '#{pane_id}'
    return
  fi
  if alive "$(tmux show -wqv -t "$pane" @ai_pane)"; then
    echo "$pane"
    return
  fi
  session=$(tmux display -p -t "$pane" '#{session_id}')
  while read -r _ w; do # other windows of the session, most recently used first
    if alive "$(tmux show -wqv -t "$w" @ai_pane)"; then
      tmux display -p -t "$w" '#{pane_id}'
      return
    fi
  done < <(tmux list-windows -t "$session" -F '#{window_activity} #{window_id}' | sort -rn)
  tmux list-windows -t "$session" -F '#{window_index} #{pane_id}' | sort -n | head -n 1 | cut -d' ' -f2
}

this_pane() {
  [[ -n ${TMUX:-} ]] || { echo "Not inside tmux, so there is no Claude pane to send to." >&2; exit 1; }
  echo "${TMUX_PANE:-$(tmux display -p '#{pane_id}')}"
}

# The last command line in a pane and everything it printed. Prompt lines start with "~>" (the format
# in starship/starship.toml). Back at a prompt: the command before it. While one runs: all since its
# prompt. No prompt in sight: the last 100 lines. Long output keeps its first line and last 300.
last_output() {
  tmux capture-pane -p -J -t "$1" -S -5000 | awk '
    { l[++n] = $0 }
    END {
      while (n > 0 && l[n] ~ /^[[:space:]]*$/) n--
      last = 0; prev = 0
      for (i = 1; i <= n; i++) if (l[i] ~ /^~>/) { prev = last; last = i }
      if (last == 0) { from = (n > 100 ? n - 99 : 1); to = n }
      else if (last == n) { from = prev; to = n - 1 }
      else { from = last; to = n }
      if (from == 0 || to < from) exit
      if (to - from > 300) {
        print l[from]
        print "… (" (to - from - 300) " lines cut) …"
        from = to - 299
      }
      for (i = from; i <= to; i++) print l[i]
    }'
}

# A GitHub Actions job's log, cut to where it failed: from 100 lines before its first ##[error] to 5
# after its last (at most 200 lines), without timestamps. No error marked: the last 150 lines.
job_log_tail() {
  tr -d '\r' | sed -E 's/^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9:.]+Z //' | awk '
    { l[++n] = $0; if ($0 ~ /^##\[error\]/) { if (!first) first = n; last = n } }
    END {
      if (!first) { from = (n > 150 ? n - 149 : 1); to = n }
      else { from = (first > 100 ? first - 100 : 1); to = (last + 5 < n ? last + 5 : n) }
      if (to - from >= 200) from = to - 199
      for (i = from; i <= to; i++) print l[i]
    }'
}

popup() { # <client> <origin> <file> <title>: the editor in a tmux popup; removes <file> after
  tmux display-popup -c "$1" -E -w 85% -h 75% -T " send to Claude " \
    -e "AI_ORIGIN=$2" -e "AI_FILE=$3" -e "AI_TITLE=$4" "$here/ai-send.sh popup-run"
}

fence() { echo '```'; cat; echo '```'; }

case ${1:-} in
  home) home "$2" ;;

  popup-run)
    "$here/notes.sh" compose "$AI_ORIGIN" "$AI_FILE" "$AI_TITLE" || true
    rm -f "$AI_FILE"
    ;;

  output)
    pane=$2 client=$3
    if [[ -n $(tmux show -pqv -t "$pane" @ai_window) ]]; then
      tmux display-message -c "$client" "That's the Claude pane: press prefix y in the pane whose output you want to send"
      exit 0
    fi
    name=$(tmux display -p -t "$pane" '#{session_name}:#{window_name}')
    body=$(last_output "$pane")
    if [[ -z $body ]]; then
      tmux display-message -c "$client" "No command output in this pane to send"
      exit 0
    fi
    tmp=$(mktemp "${TMPDIR:-/tmp}/ai-send.XXXXXX")
    { echo; echo "The last command in the $name pane and its output:"; fence <<<"$body"; } >"$tmp"
    popup "$client" "$(home "$pane")" "$tmp" "output of $name"
    ;;

  ci)
    pane=$2 client=$3
    tmux display-popup -c "$client" -E -w 85% -h 75% -T " CI failures " \
      -e "AI_ORIGIN=$(home "$pane")" -e "AI_DIR=$(tmux display -p -t "$pane" '#{session_path}')" \
      "$here/ai-send.sh ci-run"
    ;;

  ci-run)
    pause() { read -rsn1 -p "Press any key to close."; }
    echo "Looking up the pull request for this branch…"
    if ! json=$("$here/gh-for.sh" "$AI_DIR" pr view --json number,url,statusCheckRollup 2>&1); then
      echo "No pull request found for this branch: $json"
      pause
      exit 0
    fi
    number=$(jq -r .number <<<"$json")
    failing=$(jq -r --argjson bad "$bad" '.statusCheckRollup[]?
      | select((.conclusion // .state // "") as $x | $bad | index($x))
      | [(.name // .context // "check"), (.detailsUrl // .targetUrl // "")] | @tsv' <<<"$json")
    if [[ -z $failing ]]; then
      echo "No failing checks on PR #$number."
      pause
      exit 0
    fi
    tmp=$(mktemp "${TMPDIR:-/tmp}/ai-send.XXXXXX")
    {
      echo
      echo "These CI checks fail on PR #$number ($(jq -r .url <<<"$json")):"
      while IFS=$'\t' read -r name link; do
        echo
        echo "## $name"
        echo "$link"
        if [[ $link =~ /actions/runs/[0-9]+/job/([0-9]+) ]]; then
          echo "Fetching the log of $name…" >&2
          # GitHub's job-log API, not `gh run view --log-failed`: older gh versions return nothing there.
          "$here/gh-for.sh" "$AI_DIR" api "repos/{owner}/{repo}/actions/jobs/${BASH_REMATCH[1]}/logs" 2>&1 |
            job_log_tail | fence
        else
          echo "(Not a GitHub Actions check, so no log here: the link above has it.)"
        fi
      done <<<"$failing"
    } >"$tmp"
    "$here/notes.sh" compose "$AI_ORIGIN" "$tmp" "CI failures on PR #$number" || true
    rm -f "$tmp"
    ;;

  hooks)
    origin=$(home "$(this_pane)")
    top=$(git rev-parse --show-toplevel)
    tmp=$(mktemp "${TMPDIR:-/tmp}/ai-send.XXXXXX")
    echo "Running the pre-commit hook on what is staged…"
    set +e
    (cd "$top" && git hook run --ignore-missing pre-commit) 2>&1 | tee "$tmp.out"
    status=${PIPESTATUS[0]}
    set -e
    if ((status == 0)); then
      echo "The pre-commit hook passes: nothing to send."
      rm -f "$tmp" "$tmp.out"
      exit 0
    fi
    { echo; echo "The pre-commit hook fails on my staged changes. Fix what it reports, but don't commit:"; tail -n 300 "$tmp.out" | fence; } >"$tmp"
    "$here/notes.sh" compose "$origin" "$tmp" "pre-commit hook output" || true
    rm -f "$tmp" "$tmp.out"
    ;;

  file)
    "$here/notes.sh" compose "$(home "$(this_pane)")" "$2" "${3:-send to Claude}" || true
    ;;

  *)
    echo "usage: ai-send.sh output|ci <pane> <client> | hooks | file <file> <title> | home <pane>" >&2
    exit 1
    ;;
esac
