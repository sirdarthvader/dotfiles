#!/usr/bin/env bash
# Bring every Claude back after a restart, each on its own conversation.
# tmux-resurrect saves and restores the layout (sessions, windows, panes) but not what ran in them.
# So next to each of its saves this writes down which panes held a Claude and their session ids
# (@ai_session, set by ai-notify.sh), and after its restore it starts `claude --resume <id>` in them.
# An AI pane managed by ai.sh (prefix a) is linked to its window again, hidden or docked as it was.
# Run by tmux-resurrect's hooks (tmux.conf). The list is as old as the last save: 15 minutes at most.
# usage: ai-restore.sh save | restore
set -euo pipefail
file=${AI_RESTORE_FILE:-${XDG_STATE_HOME:-$HOME/.local/state}/tmux-ai/panes}
us=$'\x1f'

case ${1:-} in
  save)
    mkdir -p "$(dirname "$file")"
    while IFS=$us read -r sid session window pane cwd owner; do
      [[ -n $sid ]] || continue
      # The owner window is saved as session:index, since window ids change across a restart.
      [[ -z $owner ]] || owner=$(tmux display -p -t "$owner" '#{session_name}:#{window_index}' 2>/dev/null || true)
      printf '%s\n' "$sid$us$session$us$window$us$pane$us$cwd$us$owner"
    done < <(tmux list-panes -a -F \
      "#{@ai_session}$us#{session_name}$us#{window_index}$us#{pane_index}$us#{pane_current_path}$us#{@ai_window}") >"$file.tmp"
    mv "$file.tmp" "$file"
    ;;
  restore)
    [[ -f $file ]] || exit 0
    while IFS=$us read -r sid session window pane cwd owner; do
      id=$(tmux display -p -t "=$session:$window.$pane" '#{pane_id}' 2>/dev/null) || continue
      [[ -n $id && -d $cwd ]] || continue
      if [[ -n $owner ]]; then
        # ai.sh's pane: Claude is the pane's own process, as when prefix a opened it.
        owner_id=$(tmux display -p -t "=$owner" '#{window_id}' 2>/dev/null) || continue
        env=()
        while IFS= read -r kv; do [[ -z $kv ]] || env+=(-e "$kv"); done < <(~/.config/tmux/dir-env.sh "$cwd" 2>/dev/null || true)
        tmux respawn-pane -k ${env[@]+"${env[@]}"} -t "$id" -c "$cwd" "claude --ide --resume $sid || claude --ide"
        tmux set -w -t "$owner_id" @ai_pane "$id" \; set -p -t "$id" @ai_window "$owner_id"
      else
        # A Claude you started by hand in a shell: type the command, so the shell stays under it.
        tmux send-keys -t "$id" "claude --resume $sid" Enter
      fi
    done <"$file"
    ;;
  *) echo "usage: ai-restore.sh save | restore" >&2; exit 1 ;;
esac
