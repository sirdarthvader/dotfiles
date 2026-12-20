#!/usr/bin/env bash
# Claude Code hook for the agent's lifecycle events: keeps each Claude pane's state in tmux, shows it
# on the window tab, plays a sound and sends a macOS notification when it wants you, and keeps the
# Mac awake while any agent is working.
#
#   state     tab   set by
#   working   ⟳     UserPromptSubmit, PostToolUse
#   waiting   ●     Notification (permission prompt, question)
#   done      ✓     Stop
#   failed    ✗     StopFailure
#   idle            SessionStart; also a "working" pane that sat at its prompt for 60s (interrupted)
#
# The pane keeps @ai_state / @ai_since / @ai_msg (read by ai-board.sh, prefix b) and @ai_session,
# the conversation's id (ai-restore.sh resumes it after a restart; ai-history.sh finds live ones). The window that
# owns the pane gets @ai_alert (the icon) and @ai_color for the status bar; tmux.conf clears ✓ and ✗
# once you look at the window. Sounds: `tmux set -g @ai_sounds off` silences them.
# usage: ai-notify.sh              (hook: JSON on stdin)
#        ai-notify.sh awake-loop   (internal: runs under caffeinate until no agent is working)

# Headless helper calls (ai-commit.sh) set AI_HOOKS_OFF: they are not an agent to show.
[[ -n ${AI_HOOKS_OFF:-} ]] && exit 0

if [[ ${1:-} == awake-loop ]]; then
  while tmux list-panes -a -F '#{@ai_state}' 2>/dev/null | grep -qx working; do sleep 20; done
  exit 0
fi

# Fields are split on the unit separator (0x1f): unlike a tab, it keeps empty fields in place.
us=$'\x1f'
IFS=$us read -r event type sid msg < <(jq -r '[.hook_event_name // "", .notification_type // "", .session_id // "", (.message // "" | gsub("\n"; " "))] | join("\u001f")')
pane=${TMUX_PANE:-}
[[ -n $pane ]] || exit 0 # not in tmux: nothing to show (iTerm2 / Orca have their own hooks)

IFS=$us read -r was win session owner visible < <(tmux display -p -t "$pane" \
  "#{@ai_state}$us#{window_id}$us#{session_name}$us#{@ai_window}$us#{&&:#{window_active},#{session_attached}}")
# While hidden in the _ai stash, the tab to mark is the owner window's.
if [[ $session == _ai && -n $owner ]]; then win=$owner visible=0; fi

case $event in
  UserPromptSubmit | PostToolUse) state=working icon="⟳" color="#04d1f9" ;;
  Notification)
    if [[ $type == idle_prompt ]]; then
      # Sitting at an empty prompt for 60s. Stop already reported a finished turn; a pane still
      # marked "working" here was interrupted (Esc fires no Stop), so it is idle.
      [[ $was == working ]] || exit 0
      state=idle icon="" color=""
    else
      state=waiting icon="●" color="#f1fc79" sound=Funk
      [[ -n $msg ]] || msg="Needs your input"
    fi
    ;;
  Stop) state="done" icon="✓" color="#37f499" sound=Glass msg="Finished" ;;
  StopFailure) state=failed icon="✗" color="#f16c75" sound=Basso msg="Stopped on an error" ;;
  SessionStart) state=idle icon="" color="" ;;
  SessionEnd)
    tmux set -pu -t "$pane" @ai_state \; set -pu -t "$pane" @ai_since \; set -pu -t "$pane" @ai_msg \; \
      set -pu -t "$pane" @ai_session \; \
      set -wu -t "$win" @ai_alert \; set -wu -t "$win" @ai_color 2>/dev/null
    exit 0
    ;;
  *) exit 0 ;;
esac

# Every tool call lands here: nothing to do when the pane is already marked working.
[[ $state == working && $was == working ]] && exit 0

# A finished turn you are looking at needs no mark on its tab.
if [[ $visible == 1 && ($state == "done" || $state == failed) ]]; then icon=""; fi

tmux set -p -t "$pane" @ai_state "$state" \; set -p -t "$pane" @ai_since "$(date +%s)" \; \
  set -p -t "$pane" @ai_msg "$msg" \; set -p -t "$pane" @ai_session "$sid" 2>/dev/null
if [[ -n $icon ]]; then
  tmux set -w -t "$win" @ai_alert "$icon" \; set -w -t "$win" @ai_color "$color" 2>/dev/null
else
  tmux set -wu -t "$win" @ai_alert \; set -wu -t "$win" @ai_color 2>/dev/null
fi

# Keep the Mac awake while any agent works: one caffeinate that ends by itself when none is.
# Started through the tmux server (run-shell -b): Claude kills what a hook leaves running.
if [[ $state == working ]] && ! pgrep -qf 'ai-notify.sh awake-loop'; then
  tmux run-shell -b "caffeinate -i ~/.config/tmux/ai-notify.sh awake-loop"
fi

# Tell you, unless you are looking right at it: a sound, plus a notification when Ghostty is in the back.
if [[ -n ${sound:-} ]]; then
  front=0
  if lsappinfo info -only name "$(lsappinfo front)" | grep -qi ghostty; then front=1; fi
  if [[ $visible != 1 || $front == 0 ]] && [[ $(tmux show -gqv @ai_sounds) != off ]]; then
    tmux run-shell -b "afplay /System/Library/Sounds/$sound.aiff"
  fi
  if [[ $front == 0 ]]; then
    title="Claude · $(tmux display -p -t "$win" '#{session_name}')"
    osascript -e 'on run argv' \
      -e 'display notification (item 1 of argv) with title (item 2 of argv)' \
      -e 'end run' "$msg" "$title" >/dev/null 2>&1
  fi
fi
exit 0
