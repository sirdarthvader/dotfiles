#!/usr/bin/env bash
# Agent board (prefix b): every Claude pane in every tmux session, the ones that need you first.
# The preview shows the pane's screen (its last reply); Enter jumps to it.
# States come from ai-notify.sh (Claude hooks), so a Claude shows up after its first event.
# usage: ai-board.sh              the picker (run inside a tmux popup)
#        ai-board.sh list         just the rows
#        ai-board.sh jump <pane>  go to that pane
set -euo pipefail

rows() {
  local now pane state since msg session window owner rank icon age where us=$'\x1f'
  now=$(date +%s)
  while IFS=$us read -r pane state since session window owner msg; do
    [[ -n $state ]] || continue
    case $state in
      waiting) rank=1 icon=$'\e[38;2;241;252;121m● needs you\e[0m' ;;
      failed) rank=2 icon=$'\e[38;2;241;108;117m✗ failed   \e[0m' ;;
      done) rank=3 icon=$'\e[38;2;55;244;153m✓ done     \e[0m' ;;
      working) rank=4 icon=$'\e[38;2;4;209;249m⟳ working  \e[0m' ;;
      *) rank=5 icon=$'\e[38;2;112;129;208m· idle     \e[0m' ;;
    esac
    # A pane hidden in the _ai stash belongs to its owner window.
    where="$session:$window"
    if [[ $session == _ai && -n $owner ]]; then
      where=$(tmux display -p -t "$owner" '#{session_name}:#{window_name}' 2>/dev/null || echo "$where")
    fi
    age=$(((now - ${since:-now}) / 60))
    if ((age >= 60)); then age="$((age / 60))h$((age % 60))m"; else age="${age}m"; fi
    printf '%s\t%s\t%s\t%-28s %6s  %s\n' "$rank" "$pane" "$icon" "$where" "$age" "$msg"
  done < <(tmux list-panes -a -F \
    "#{pane_id}$us#{@ai_state}$us#{@ai_since}$us#{session_name}$us#{window_name}$us#{@ai_window}$us#{@ai_msg}") |
    sort -t $'\t' -k1,1n -k4 | cut -f2-
}

if [[ ${1:-} == list ]]; then rows; exit 0; fi

if [[ ${1:-} == jump ]]; then
  pane=$2
else
  # shellcheck disable=SC2016
  pick=$(rows | fzf --ansi --delimiter=$'\t' --with-nth=2.. --no-multi --reverse --height=100% \
    --prompt='agent> ' --header='Enter: jump to it · Esc: close' \
    --preview 'tmux capture-pane -ep -t {1} | grep -v "^[[:space:]]*$" | tail -n "$FZF_PREVIEW_LINES"' \
    --preview-window=down:65%:wrap) || exit 0
  [[ -n $pick ]] || exit 0
  pane=${pick%%$'\t'*}
fi

owner=$(tmux show -pqv -t "$pane" @ai_window)
if [[ -n $owner && -n $(tmux display -p -t "$owner" '#{window_id}' 2>/dev/null) ]]; then
  # An AI pane managed by ai.sh: go to its window, bring it back if hidden, and focus it.
  tmux switch-client -t "$owner"
  ~/.config/tmux/ai.sh focus "$pane"
else
  tmux switch-client -t "$pane"
fi
