#!/usr/bin/env bash
# Claude Code hook (UserPromptSubmit): copy every prompt you send, typed or dictated with /voice,
# into today's note for this repo (~/.config/tmux/notes.sh). Slash commands are skipped.
# Prints nothing: a UserPromptSubmit hook's output would be added to Claude's context.
input=$(cat)
prompt=$(jq -r '.prompt // empty' <<<"$input")
cwd=$(jq -r '.cwd // empty' <<<"$input")
[[ -z $prompt || $prompt == /* ]] && exit 0
~/.config/tmux/notes.sh log "${cwd:-$PWD}" "$prompt" >/dev/null 2>&1
exit 0
