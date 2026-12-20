#!/usr/bin/env bash
# The environment that belongs to a folder, as KEY=VALUE lines. zsh/zshrc's cd hook exports them in
# your shells, and ai.sh gives them to the Claude panes it opens, so both match the repo they are in:
#   GH_TOKEN   the token of the repo's GitHub account, when ~/.config/gh-accounts has a line for
#              its owner (tmux/gh-for.sh); nothing otherwise, so gh's active account is used
#   PORT, ORCA_ROOT_PATH, ORCA_WORKTREE_PATH, ORCA_WORKSPACE_NAME   inside a worktree made by wt
# usage: dir-env.sh <dir>
set -uo pipefail

here=$(cd "$(dirname "$(readlink "${BASH_SOURCE[0]}" || echo "${BASH_SOURCE[0]}")")" && pwd)
dir=$(cd "${1:-.}" 2>/dev/null && pwd -P) || exit 0
top=$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null) || exit 0
top=$(cd "$top" && pwd -P)

account=$("$here/gh-for.sh" --account "$top")
if [[ -n $account ]] && token=$(gh auth token --user "$account" 2>/dev/null) && [[ -n $token ]]; then
  echo "GH_TOKEN=$token"
fi

if [[ $top == */.claude/worktrees/* ]]; then
  root=${top%%/.claude/worktrees/*}
  name=${top#"$root"/.claude/worktrees/}
  name=${name%%/*}
  echo "ORCA_ROOT_PATH=$root"
  echo "ORCA_WORKTREE_PATH=$root/.claude/worktrees/$name"
  echo "ORCA_WORKSPACE_NAME=$name"
  port=$("$here/wt.sh" port "$root/.claude/worktrees/$name" 2>/dev/null)
  [[ -z $port ]] || echo "PORT=$port"
fi
exit 0
