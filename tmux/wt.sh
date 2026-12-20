#!/usr/bin/env bash
# Parallel tasks in git worktrees: one task = one worktree = one branch = one tmux session = one Claude.
# A worktree lives in <repo>/.claude/worktrees/<name> (the layout `claude -w` uses) on branch
# worktree-<name>, and gets its own session "<repo>@<name>" with windows code (nvim), run and shell.
#
# A repo can describe its worktrees in orca.yaml at its root, the file the Orca app reads:
#   scripts.setup             runs in the run window of a new worktree (bash, stops at the first error)
#   scripts.archive           runs in the worktree before `wtrm` removes it (from the main checkout's file)
#   setupAgentStartupPolicy   wait-for-setup: a Claude started with -p waits until setup succeeds
#   defaultTabs               windows to open: [{title, command, color}], in place of the shell window
#   worktree.sharedDirectories  gitignored folders linked from the main checkout (node_modules, .cache)
# Without a setup script, `pnpm install` runs when the repo has pnpm-lock.yaml.
# Gitignored .env* files, .claude/settings.local.json and what .worktreeinclude lists are copied (APFS
# clones: instant, no extra disk). Each worktree gets its own PORT (from 3001), and ORCA_ROOT_PATH,
# ORCA_WORKTREE_PATH, ORCA_WORKSPACE_NAME, in its session and in any shell that cds into it.
#
# usage (zsh/zshrc wraps these):
#   wt <name> [--from <ref>] [-p <task>] [--wait]   new worktree off origin's default branch, or off <ref>
#   wt [<name>] --pr <n> [-p <task>]                 check out PR #n (name: pr-<n>)
#   wt [<name>] --issue <n> [-p <task>]              new branch for issue #n; Claude starts on it (issue-<n>)
#   wtls                                             every worktree: branch, changes, ↑↓, PR, Claude, port
#   wtrm <name>                                      archive script, remove, close sessions, branch if merged
#   wtclean                                          remove all merged worktrees, after one confirmation
#   wt.sh port <dir>                                 (internal) the port of a worktree, or nothing
set -euo pipefail
shopt -s nullglob

here=$(cd "$(dirname "$(readlink "${BASH_SOURCE[0]}" || echo "${BASH_SOURCE[0]}")")" && pwd)
ports=${XDG_STATE_HOME:-$HOME/.local/state}/wt/ports # "<port> TAB <worktree dir>" per line

die() { echo "wt: $*" >&2; exit 1; }
say() { echo "wt: $*" >&2; }

repo_root() { # the main checkout, from anywhere in the repo or one of its worktrees
  local common
  common=$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null) || die "not in a git repo"
  (cd "${common%/.git}" && pwd -P)
}

default_ref() { # origin's default branch (origin/main), or HEAD when origin doesn't say
  git -C "$1" symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null || echo HEAD
}

orca_json() { # <dir>: its orca.yaml as JSON; {} when there is none or it can't be read
  local f=$1/orca.yaml out
  [[ -f $f ]] || { echo '{}'; return; }
  if command -v ruby >/dev/null &&
    out=$(ruby -ryaml -rjson -e 'd = YAML.safe_load(File.read(ARGV[0]), aliases: true); puts JSON.generate(d.is_a?(Hash) ? d : {})' "$f" 2>/dev/null); then
    echo "$out"
  elif command -v yq >/dev/null && out=$(yq -o=json '.' "$f" 2>/dev/null); then
    echo "$out"
  else
    say "can't read $f (invalid YAML, or no ruby or yq to read it): ignoring it"
    echo '{}'
  fi
}

clone() { # <src> <dest dir>: APFS clone when possible, a plain copy otherwise
  cp -cR "$1" "$2" 2>/dev/null || cp -R "$1" "$2"
}

port_of() { # <dir>
  [[ -f $ports ]] || return 0
  awk -F'\t' -v d="$1" '$2 == d { print $1; exit }' "$ports"
}

port_for() { # <dir>: its port, picking the lowest free one from 3001 the first time
  local p
  p=$(port_of "$1")
  if [[ -n $p ]]; then echo "$p"; return; fi
  mkdir -p "$(dirname "$ports")"
  touch "$ports"
  # Forget worktrees that are gone, then take the first port that is neither listed nor listening.
  awk -F'\t' '{ if (system("test -d \"" $2 "\"") == 0) print }' "$ports" >"$ports.tmp" && mv "$ports.tmp" "$ports"
  p=3001
  while awk -F'\t' -v p="$p" '$1 == p { f = 1 } END { exit !f }' "$ports" ||
    lsof -nP -iTCP:"$p" -sTCP:LISTEN >/dev/null 2>&1; do
    p=$((p + 1))
  done
  printf '%s\t%s\n' "$p" "$1" >>"$ports"
  echo "$p"
}

port_free() { # <dir>
  [[ -f $ports ]] || return 0
  awk -F'\t' -v d="$1" '$2 != d' "$ports" >"$ports.tmp" && mv "$ports.tmp" "$ports"
}

valid_rel() { # <path>: repo-relative, no empty, ., .. or .git parts (Orca's rule for sharedDirectories)
  local part
  [[ -n $1 && $1 != /* ]] || return 1
  IFS=/ read -ra parts <<<"$1"
  for part in ${parts[@]+"${parts[@]}"}; do
    [[ -n $part && $part != . && $part != .. && $part != .git ]] || return 1
  done
}

copy_ignored() { # <root> <dir>: the gitignored files a fresh checkout lacks
  local root=$1 dir=$2 f p rel
  for f in "$root"/.env*; do
    rel=${f#"$root"/}
    git -C "$root" check-ignore -q -- "$rel" && [[ ! -e $dir/$rel ]] && clone "$f" "$dir/"
  done
  # Claude's local permissions, plus what the repo lists in .worktreeinclude (gitignore syntax, the
  # same file `claude -w` reads).
  while IFS= read -r p; do
    [[ -n $p && -e $root/$p ]] || continue
    git -C "$root" check-ignore -q -- "$p" || continue
    p=${p%/}
    [[ -e $dir/$p ]] && continue
    mkdir -p "$dir/$(dirname "$p")"
    clone "$root/$p" "$dir/$(dirname "$p")/"
  done < <(
    echo .claude/settings.local.json
    if [[ -f $root/.worktreeinclude ]]; then
      git -C "$root" ls-files -oi --directory --exclude-from=.worktreeinclude
    fi
  )
}

link_shared() { # <root> <dir> <json of the main checkout's orca.yaml>
  local root=$1 dir=$2 d
  while IFS= read -r d; do
    d=${d%/}
    if ! valid_rel "$d"; then say "sharedDirectories: skipped \"$d\" (must be a plain path inside the repo)"; continue; fi
    if [[ ! -d $root/$d ]] || ! git -C "$root" check-ignore -q -- "$d"; then
      say "sharedDirectories: skipped $d (it must exist in the main checkout and be gitignored)"
      continue
    fi
    [[ -e $dir/$d || -L $dir/$d ]] && continue
    mkdir -p "$(dirname "$dir/$d")"
    ln -s "$root/$d" "$dir/$d"
    # A "node_modules/" rule matches folders, not a link to one: list the link in the repo's own
    # exclude file (shared by all its worktrees, never committed), or git sees it as a new file.
    if ! git -C "$dir" check-ignore -q -- "$d"; then
      local exclude
      exclude=$(git -C "$root" rev-parse --path-format=absolute --git-common-dir)/info/exclude
      mkdir -p "$(dirname "$exclude")"
      grep -qxF "/$d" "$exclude" 2>/dev/null || echo "/$d" >>"$exclude"
    fi
  done < <(jq -r '.worktree.sharedDirectories[]? | strings' <<<"$3" | head -n 100)
}

session_name() { "$here/sessionizer.sh" --name "$1"; }

# ── wt <name> ──────────────────────────────────────────────
cmd_new() {
  local name="" from="" pr="" issue="" task="" wait=0
  while (($#)); do
    case $1 in
      --from) from=${2:?--from needs a branch, commit or remote branch}; shift 2 ;;
      --pr) pr=${2:?--pr needs a PR number}; shift 2 ;;
      --issue) issue=${2:?--issue needs an issue number}; shift 2 ;;
      -p | --prompt) task=${2:?-p needs the task, in quotes}; shift 2 ;;
      --wait) wait=1; shift ;;
      -h | --help) sed -n '/^# usage/,/^set -euo/p' "${BASH_SOURCE[0]}" | sed '$d'; exit 0 ;;
      -*) die "unknown option $1 (wt --help)" ;;
      *) [[ -z $name ]] || die "one name only (got $name and $1)"; name=$1; shift ;;
    esac
  done
  [[ -z $pr || -z $issue ]] || die "--pr or --issue, not both"
  [[ -z $pr || -z $from ]] || die "--pr checks out the PR's own branch, so no --from"
  [[ -n $name ]] || name=${pr:+pr-$pr}
  [[ -n $name ]] || name=${issue:+issue-$issue}
  [[ -n $name ]] || die "usage: wt <name> [--from <ref>] [-p <task>] | wt [<name>] --pr <n> | wt [<name>] --issue <n>"
  [[ $name =~ ^[A-Za-z0-9._-]+$ ]] || die "a name uses letters, digits, . _ and - only"

  local root dir branch base json head cfg setup run="" policy tabs sname code port
  root=$(repo_root)
  dir=$root/.claude/worktrees/$name

  if [[ -n $issue ]]; then
    json=$("$here/gh-for.sh" "$root" issue view "$issue" --json title,url) || die "can't read issue #$issue"
    task="${task:+$task

}Work on GitHub issue #$issue: $(jq -r .title <<<"$json") ($(jq -r .url <<<"$json")). Read it first with: gh issue view $issue --comments"
  fi

  if [[ -d $dir ]]; then
    say "worktree $name exists: opening it"
  else
    git -C "$root" fetch -q origin 2>/dev/null || say "couldn't fetch origin: using what is here"
    if [[ -n $pr ]]; then
      json=$("$here/gh-for.sh" "$root" pr view "$pr" --json headRefName,isCrossRepository) || die "can't read PR #$pr"
      head=$(jq -r .headRefName <<<"$json")
      if [[ $(jq -r .isCrossRepository <<<"$json") == true ]]; then
        branch=pr-$pr # from a fork: its branch isn't on origin
        git -C "$root" fetch -q origin "pull/$pr/head" || die "can't fetch PR #$pr"
        if git -C "$root" show-ref -q --verify "refs/heads/$branch"; then
          git -C "$root" worktree add "$dir" "$branch"
        else
          git -C "$root" worktree add -b "$branch" "$dir" FETCH_HEAD
        fi
      else
        branch=$head
        git -C "$root" fetch -q origin "$head" || die "can't fetch $head"
        if git -C "$root" show-ref -q --verify "refs/heads/$branch"; then
          git -C "$root" worktree add "$dir" "$branch" || die "branch $branch is checked out somewhere else (git worktree list)"
        else
          git -C "$root" worktree add --track -b "$branch" "$dir" "origin/$head"
        fi
      fi
    else
      branch=worktree-$name
      base=${from:-$(default_ref "$root")}
      if ! git -C "$root" rev-parse -q --verify "$base^{commit}" >/dev/null; then
        if git -C "$root" rev-parse -q --verify "origin/$base^{commit}" >/dev/null; then
          base=origin/$base # a branch that is only on origin
        else
          die "no branch or commit called $base"
        fi
      fi
      git -C "$root" worktree add --no-track -b "$branch" "$dir" "$base"
    fi
    copy_ignored "$root" "$dir"
    link_shared "$root" "$dir" "$(orca_json "$root")"
  fi

  # The new worktree's own orca.yaml: setup, startup policy, tabs.
  cfg=$(orca_json "$dir")
  setup=$(jq -r '.scripts.setup // empty | strings' <<<"$cfg")
  policy=$(jq -r '.setupAgentStartupPolicy // "start-immediately"' <<<"$cfg")
  [[ $policy == wait-for-setup ]] && wait=1
  if [[ -n $setup ]]; then
    local script
    script=$(git -C "$dir" rev-parse --absolute-git-dir)/wt-setup.sh # outside the worktree's files
    printf '%s\n' "$setup" >"$script"
    run="bash -e $(printf %q "$script")"
  elif [[ -f $dir/pnpm-lock.yaml ]]; then
    run="pnpm install"
  fi

  port=$(port_for "$dir")
  sname=$(session_name "$dir")
  if ! tmux has-session -t "=$sname" 2>/dev/null; then
    tmux new-session -d -s "$sname" -c "$dir" -n code \
      -e "PORT=$port" -e "ORCA_ROOT_PATH=$root" -e "ORCA_WORKTREE_PATH=$dir" -e "ORCA_WORKSPACE_NAME=$name"
    tmux send-keys -t "=$sname:code" nvim Enter
    tmux new-window -d -t "=$sname:" -n run -c "$dir"
    tabs=0
    while IFS= read -r tab; do
      local title command color
      title=$(jq -r '.title // empty | strings' <<<"$tab")
      command=$(jq -r '.command // empty | strings' <<<"$tab")
      color=$(jq -r '.color // empty | strings' <<<"$tab")
      [[ -n $title$command$color ]] || continue
      [[ -n $title ]] || title=${command%% *}
      [[ -n $title ]] || title=tab
      tmux new-window -d -t "=$sname:" -n "$title" -c "$dir"
      [[ -z $command ]] || tmux send-keys -t "=$sname:$title" "$command" Enter
      if [[ $color =~ ^#([0-9a-fA-F])([0-9a-fA-F])([0-9a-fA-F])$ ]]; then
        color="#${BASH_REMATCH[1]}${BASH_REMATCH[1]}${BASH_REMATCH[2]}${BASH_REMATCH[2]}${BASH_REMATCH[3]}${BASH_REMATCH[3]}"
      fi
      [[ ! $color =~ ^#[0-9a-fA-F]{6}$ ]] || tmux set -w -t "=$sname:$title" @wt_color "$color"
      tabs=$((tabs + 1))
    done < <(jq -c '.defaultTabs[]? | objects' <<<"$cfg" | head -n 256)
    ((tabs > 0)) || tmux new-window -d -t "=$sname:" -n shell -c "$dir"

    # Setup in the run window, then Claude on the task: right away, or once setup succeeds.
    code=$(tmux display -p -t "=$sname:code" '#{pane_id}')
    if [[ -n $task ]]; then
      local prompt_file
      prompt_file=$(git -C "$dir" rev-parse --absolute-git-dir)/wt-task.txt
      printf '%s' "$task" >"$prompt_file"
      if ((wait)) && [[ -n $run ]]; then
        run="$run && $(printf %q "$here/wt.sh") agent $code $(printf %q "$prompt_file") || echo 'wt: setup failed, so Claude was not started'"
      else
        "$here/wt.sh" agent "$code" "$prompt_file"
      fi
    fi
    [[ -z $run ]] || tmux send-keys -t "=$sname:run" "$run" Enter
  elif [[ -n $task ]]; then
    say "session $sname is already open: give Claude the task there"
  fi

  "$here/sessionizer.sh" "$dir"
}

# wt.sh agent <pane> <prompt file>: open Claude beside <pane> with the file's text as its first message.
cmd_agent() {
  local text
  text=$(<"$2")
  AI_PROMPT=$text "$here/ai.sh" ask "$1" || say "a Claude pane is already open in that window"
}

# ── wtrm <name> ────────────────────────────────────────────
cmd_rm() {
  local name=${1:-} force_branch=${2:-}
  [[ -n $name ]] || die "usage: wtrm <name>"
  local root dir branch archive sname pane cwd ai=()
  root=$(repo_root)
  dir=$root/.claude/worktrees/$name
  [[ -d $dir ]] || die "no worktree at $dir"
  [[ $(pwd -P)/ != "$dir"/* ]] || die "run this from outside the worktree (e.g. the main repo)"
  branch=$(git -C "$dir" branch --show-current)

  # The main checkout's scripts.archive, run in the worktree. A failure stops here unless you say go on.
  archive=$(jq -r '.scripts.archive // empty | strings' <<<"$(orca_json "$root")")
  if [[ -n $archive ]]; then
    say "running scripts.archive in $name"
    if ! (cd "$dir" && ORCA_ROOT_PATH=$root ORCA_WORKTREE_PATH=$dir ORCA_WORKSPACE_NAME=$name bash -e -c "$archive"); then
      read -r -p "wt: the archive script failed. Remove $name anyway? [y/N] " ok
      [[ $ok == [yY]* ]] || exit 1
    fi
  fi

  # Claude panes hidden by prefix a live in the "_ai" session; find this worktree's before it's gone.
  if tmux info >/dev/null 2>&1; then
    while read -r pane cwd; do [[ $cwd/ != "$dir"/* ]] || ai+=("$pane"); done \
      < <(tmux list-panes -s -t "=_ai" -F '#{pane_id} #{pane_current_path}' 2>/dev/null)
  fi
  git -C "$root" worktree remove "$dir" || exit 1
  if tmux info >/dev/null 2>&1; then
    sname=$(tr '.:' '__' <<<"$(basename "$root")@$name") # same naming as sessionizer.sh
    # Run from a shell in that very session: move to the previous session first, or tmux drops you out.
    if [[ -n ${TMUX:-} && $(tmux display -p '#{session_name}' 2>/dev/null) == "$sname" ]]; then
      tmux switch-client -l 2>/dev/null || tmux switch-client -n 2>/dev/null || true
    fi
    tmux kill-session -t "=_popup_$sname" 2>/dev/null || true
    tmux kill-session -t "=$sname" 2>/dev/null || true
    for pane in ${ai[@]+"${ai[@]}"}; do tmux kill-pane -t "$pane" 2>/dev/null || true; done
  fi
  port_free "$dir"
  [[ -n $branch ]] || return 0
  if git -C "$root" branch -d "$branch" >/dev/null 2>&1; then
    say "removed $name and its branch $branch"
  elif [[ $force_branch == force ]]; then
    git -C "$root" branch -D "$branch" >/dev/null && say "removed $name and its branch $branch (its PR was merged)"
  else
    say "removed $name; kept branch $branch (not merged). Delete it with: git branch -D $branch"
  fi
}

# Open PRs first, so a branch with an open and an old closed PR shows the open one.
pr_list() { "$here/gh-for.sh" "$1" pr list --state all --limit 300 --json number,state,isDraft,headRefName 2>/dev/null || echo '[]'; }

worktrees() { # <root>: "path TAB branch" per worktree
  git -C "$1" worktree list --porcelain | awk '
    /^worktree / { if (p) print p "\t" b; p = substr($0, 10); b = "" }
    /^branch /   { b = substr($0, 19) }
    END          { if (p) print p "\t" b }'
}

# ── wtls ───────────────────────────────────────────────────
cmd_ls() {
  local root base prs states path branch name changes ab ahead behind pr claude port
  root=$(repo_root)
  base=$(default_ref "$root")
  prs=$(pr_list "$root")
  states=$(tmux list-panes -a -F '#{pane_current_path}	#{@ai_state}' 2>/dev/null | awk -F'\t' '$2 != ""' || true)
  echo "Ahead / behind: commits compared with $base."
  printf '%-22s %-32s %7s %5s %6s  %-12s %-8s %s\n' NAME BRANCH CHANGES AHEAD BEHIND PR CLAUDE PORT
  while IFS=$'\t' read -r path branch; do
    if [[ $path == "$root" ]]; then name="(main)"; else name=${path#"$root"/.claude/worktrees/}; fi
    changes=$(git -C "$path" status --porcelain 2>/dev/null | wc -l | tr -d ' ')
    ab=$(git -C "$path" rev-list --left-right --count "$base...HEAD" 2>/dev/null || echo "0	0")
    behind=${ab%%[[:space:]]*}
    ahead=${ab##*[[:space:]]}
    pr=$(jq -r --arg b "$branch" '[.[] | select(.headRefName == $b)] | sort_by(.state != "OPEN") | .[0]
      | if . == null then "" else "#\(.number) \(if .isDraft and .state == "OPEN" then "draft" else .state | ascii_downcase end)" end' <<<"$prs")
    claude=$(awk -F'\t' -v d="$path" '$1 == d || index($1, d "/") == 1 { print $2; exit }' <<<"$states")
    port=$(port_of "$path")
    printf '%-22s %-32s %7s %5s %6s  %-12s %-8s %s\n' "$name" "${branch:-(detached)}" "$changes" "$ahead" "$behind" "${pr:--}" "${claude:--}" "${port:--}"
  done < <(worktrees "$root")
}

# ── wtclean ────────────────────────────────────────────────
cmd_clean() {
  local root base prs path branch name why pr state list=() reasons=() force=()
  root=$(repo_root)
  base=$(default_ref "$root")
  prs=$(pr_list "$root")
  while IFS=$'\t' read -r path branch; do
    [[ $path == "$root"/.claude/worktrees/* && -n $branch ]] || continue
    name=${path#"$root"/.claude/worktrees/}
    why="" state=""
    pr=$(jq -r --arg b "$branch" '[.[] | select(.headRefName == $b)] | sort_by(.state != "OPEN") | .[0] | if . == null then "" else "\(.number) \(.state)" end' <<<"$prs")
    [[ -z $pr ]] || state=${pr#* }
    if [[ $state == MERGED ]]; then
      why="PR #${pr%% *} merged"
    elif [[ $state != OPEN ]] && git -C "$root" merge-base --is-ancestor "$branch" "$base" 2>/dev/null; then
      # Merged into the default branch, unless it never got a commit of its own (a fresh worktree).
      if (($(git -C "$root" reflog show --format=%gs "refs/heads/$branch" 2>/dev/null | wc -l) > 1)); then
        why="merged into $base"
      fi
    fi
    [[ -n $why ]] || continue
    if [[ -n $(git -C "$path" status --porcelain 2>/dev/null) ]]; then
      say "keeping $name: $why, but it has uncommitted changes"
      continue
    fi
    list+=("$name") reasons+=("$why")
    if [[ $state == MERGED ]]; then force+=(force); else force+=(""); fi
  done < <(worktrees "$root")
  if ((${#list[@]} == 0)); then
    echo "Nothing to clean: no worktree of $(basename "$root") is merged."
    return 0
  fi
  echo "Merged, with no uncommitted changes:"
  for i in "${!list[@]}"; do printf '  %-24s %s\n' "${list[$i]}" "${reasons[$i]}"; done
  read -r -p "Remove these ${#list[@]}, with their tmux sessions, Claude panes and branches? [y/N] " ok
  [[ $ok == [yY]* ]] || { echo "Nothing removed."; return 0; }
  for i in "${!list[@]}"; do (cmd_rm "${list[$i]}" "${force[$i]}") || say "couldn't remove ${list[$i]}"; done
}

case ${1:-} in
  new) shift; cmd_new "$@" ;;
  agent) shift; cmd_agent "$@" ;;
  rm) shift; cmd_rm "${1:-}" ;;
  ls) cmd_ls ;;
  clean) cmd_clean ;;
  port) port_of "$(cd "${2:?}" && pwd -P)" ;;
  *) die "usage: wt.sh new|ls|rm|clean ... (wt --help)" ;;
esac
