#!/usr/bin/env bash
# Claude history (prefix R): every Claude Code session on this machine, newest first.
# Type to search inside all of them (full text). The preview shows the first prompt and the last turns.
#   Enter    resume it where it ran: switches to that folder's tmux session (made if needed) and
#            opens Claude on the conversation. One that is still running is jumped to instead.
#   Ctrl+y   copy the session id
# usage: ai-history.sh   (run inside a tmux popup)
set -euo pipefail
here=$(cd "$(dirname "$(readlink "${BASH_SOURCE[0]}" || echo "${BASH_SOURCE[0]}")")" && pwd)
py="$here/ai-history.py"

# shellcheck disable=SC2016
pick=$(fzf --ansi --disabled --delimiter=$'\t' --with-nth=4 --no-multi --reverse --height=100% \
  --prompt='search all sessions> ' --header='Enter: resume · Ctrl+y: copy session id · Esc: close' \
  --bind "start:reload:$py list" --bind "change:reload:$py list {q}" \
  --bind 'ctrl-y:execute-silent(printf %s {2} | pbcopy)' \
  --preview "$py preview {1}" --preview-window=right:55%:wrap) || exit 0
[[ -n $pick ]] || exit 0
IFS=$'\t' read -r _ id cwd _ <<<"$pick"

# Still running in some pane: go there.
live=$(tmux list-panes -a -F '#{pane_id} #{@ai_session}' | awk -v id="$id" '$2 == id {print $1; exit}')
if [[ -n $live ]]; then exec ~/.config/tmux/ai-board.sh jump "$live"; fi

if [[ ! -d $cwd ]]; then
  echo "Its folder is gone: $cwd"
  echo "Claude resumes a conversation from the folder it ran in. Press any key."
  read -rsn1
  exit 0
fi

name=$(~/.config/tmux/sessionizer.sh --name "$cwd")
~/.config/tmux/sessionizer.sh "$cwd"
AI_SESSION=$id ~/.config/tmux/ai.sh resume "$(tmux display -p -t "=$name:" '#{pane_id}')"
