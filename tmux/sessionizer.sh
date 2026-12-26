#!/usr/bin/env bash
# Pick a project and switch to (or create) its tmux session with code/run/shell windows.
# Usage: sessionizer.sh [dir] [run-cmd]   (no dir = fuzzy-pick from git repos and worktrees under
# ~/Documents and ~/Dev + zoxide history; run-cmd is typed into the "run" window of a new session)
#        sessionizer.sh --name <dir>      only print the session name that dir gets
set -euo pipefail

only_name=0
if [[ ${1:-} == --name ]]; then only_name=1; shift; fi

if [[ $# -ge 1 ]]; then
  dir=$(cd "$1" && pwd)
else
  # Where projects live; a machine may have only one of these.
  roots=()
  for root in ~/Documents ~/Dev; do
    if [[ -d $root ]]; then roots+=("$root"); fi
  done
  dir=$(
    {
      zoxide query --list 2>/dev/null || true
      # Without a root, fd would search the current folder instead.
      if ((${#roots[@]})); then
        fd --hidden --type d --max-depth 5 --prune '^\.git$' "${roots[@]}" \
          --exclude node_modules --exec echo '{//}'
        # worktrees made by `wt` / `claude -w`: <repo>/.claude/worktrees/<name>
        fd --hidden --type d --max-depth 7 --exclude node_modules --exclude dist --exclude .git \
          --full-path '/\.claude/worktrees/[^/]+$' "${roots[@]}" --exec echo '{}'
      fi
    } | awk '!seen[$0]++' |
      fzf --prompt='project> ' --height=100% --no-multi \
        --preview 'eza --icons --group-directories-first -1 {}' --preview-window=right:40%
  ) || exit 0
fi

[[ -d "$dir" ]] || exit 0

# Worktrees are named <repo>@<name> so the same task name in two repos doesn't collide.
if [[ $dir == */.claude/worktrees/* ]]; then
  name="$(basename "${dir%%/.claude/worktrees/*}")@$(basename "$dir")"
else
  name=$(basename "$dir")
fi
# tmux session names can't contain '.' or ':'
name=$(tr '.:' '__' <<<"$name")
if ((only_name)); then echo "$name"; exit 0; fi

if ! tmux has-session -t "=$name" 2>/dev/null; then
  tmux new-session -d -s "$name" -c "$dir" -n code
  tmux send-keys -t "=$name:code" 'nvim' Enter
  tmux new-window -d -t "=$name:" -n run -c "$dir"
  [[ -z ${2:-} ]] || tmux send-keys -t "=$name:run" "$2" Enter
  tmux new-window -d -t "=$name:" -n shell -c "$dir"
fi

if [[ -n "${TMUX:-}" ]]; then
  tmux switch-client -t "=$name"
else
  tmux attach-session -t "=$name"
fi
