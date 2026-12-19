#!/usr/bin/env bash
# Claude Code hook (UserPromptSubmit): copy every prompt you send, typed or dictated with /voice,
# into today's note for this repo (~/.config/tmux/notes.sh). Slash commands are skipped, and so are
# Claude Code's own messages that arrive as prompts (<task-notification>, <agent-message>...).
# Prints nothing: a UserPromptSubmit hook's output would be added to Claude's context.
input=$(cat)
prompt=$(jq -r '.prompt // empty' <<<"$input")
cwd=$(jq -r '.cwd // empty' <<<"$input")
[[ -z $prompt || $prompt == /* ]] && exit 0
harness='^[[:space:]]*<(task-notification|agent-message|system-reminder|local-command|command-name)'
[[ $prompt =~ $harness ]] && exit 0
~/.config/tmux/notes.sh log "${cwd:-$PWD}" "$prompt" >/dev/null 2>&1
exit 0
