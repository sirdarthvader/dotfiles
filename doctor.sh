#!/usr/bin/env bash
# make doctor: is this machine's setup whole and working? Checks the links setup.sh makes, the tools,
# tmux (plugins loaded, sessions saved, keys), Claude Code's hooks, git, the GitHub accounts and lazygit.
#   ✓ fine   ! worth a look (with what to do)   ✗ broken (with the fix)
# Exits 1 when anything is broken. Changes nothing.
set -uo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")" || exit 1
repo=$(pwd -P)
broken=0 look=0

ok() { printf '  \033[32m✓\033[0m %s\n' "$*"; }
bad() { printf '  \033[31m✗\033[0m %s\n' "$*"; broken=$((broken + 1)); }
meh() { printf '  \033[33m!\033[0m %s\n' "$*"; look=$((look + 1)); }
section() { printf '\n\033[1m%s\033[0m\n' "$*"; }

age_min() { echo $((($(date +%s) - $(stat -f %m "$1")) / 60)); }

section "Links (./setup.sh makes them)"
lg_dir=$(lazygit --print-config-dir 2>/dev/null || echo "$HOME/Library/Application Support/lazygit")
while read -r path target; do
  path=${path/#\~/$HOME}
  path=${path//%20/ }
  link=$(readlink "$path" 2>/dev/null)
  if [[ $link == "$repo/$target" ]]; then
    ok "${path/#$HOME/~}"
  elif [[ -e $path ]]; then
    bad "${path/#$HOME/~} is not linked to this repo: run ./setup.sh"
  else
    bad "${path/#$HOME/~} is missing: run ./setup.sh"
  fi
done <<EOF
~/.zshrc zsh/zshrc
~/.config/tmux tmux
~/.tmux.conf tmux/tmux.conf
~/.config/nvim nvim
~/.config/ghostty ghostty
~/.config/starship starship
~/.config/bat bat
~/.claude/hooks claude/hooks
~/.claude/statusline.sh claude/statusline.sh
${lg_dir// /%20}/config.yml lazygit/config.yml
EOF

section "Tools (Brewfile; install the missing ones with: brew bundle --no-upgrade --file Brewfile)"
for cmd in nvim tmux fzf fd rg zoxide yazi lazygit node tree-sitter eza bat starship mise jq delta gh shellcheck magick claude ruby; do
  if command -v "$cmd" >/dev/null; then ok "$cmd"; else bad "$cmd is missing"; fi
done
if command -v gh >/dev/null; then
  v=$(gh --version | awk 'NR == 1 { print $3 }')
  first=$(command -v gh)
  if [[ $(printf '%s\n' 2.40.0 "$v" | sort -V | head -n 1) != 2.40.0 ]]; then
    bad "gh $v at $first is too old (2.40+ needed for accounts per repo); an older pin may be ahead of Homebrew's on PATH"
  else
    ok "gh $v ($first)"
  fi
fi
if command -v vox >/dev/null; then ok "vox (dictation)"; else meh "vox isn't on PATH: dictation (Ctrl+d) won't work; typing does"; fi
if command -v mmdc >/dev/null; then ok "mmdc (mermaid in nvim)"; else meh "mmdc isn't on PATH: mermaid diagrams won't draw in nvim (npm i -g @mermaid-js/mermaid-cli)"; fi

section "tmux"
if tmux info >/dev/null 2>&1; then
  if [[ -n $(tmux show -gqv @resurrect-save-script-path) ]]; then ok "plugins loaded (resurrect, continuum)"; else bad "tmux plugins aren't loaded: press prefix I, then prefix r"; fi
  last=${XDG_DATA_HOME:-$HOME/.local/share}/tmux/resurrect/last
  if [[ -e $last ]]; then
    m=$(age_min "$last")
    if ((m <= 30)); then ok "sessions saved $m min ago (every 15 min)"; else meh "last session save was $m min ago: check prefix Ctrl+s works"; fi
  else
    bad "no saved sessions yet: press prefix Ctrl+s, then run this again"
  fi
  missing=""
  for k in a b R y F v f t g; do tmux list-keys -T prefix "$k" >/dev/null 2>&1 || missing+=" $k"; done
  if [[ -z $missing ]]; then ok "keys bound: prefix a b R y F v f t g"; else bad "keys not bound:$missing (prefix r reloads the config)"; fi
else
  meh "tmux isn't running: open Ghostty, then run this again for the tmux checks"
fi

section "Claude Code (~/.claude/settings.json)"
settings=$HOME/.claude/settings.json
if [[ ! -f $settings ]]; then
  bad "no ~/.claude/settings.json: run ./setup.sh"
else
  while IFS=$'\t' read -r event cmd; do
    if jq -e --arg e "$event" --arg c "$cmd" '[.hooks[$e][]?.hooks[]?.command] | index($c)' "$settings" >/dev/null; then
      ok "$event hook: $cmd"
    else
      bad "$event hook missing: $cmd (run ./setup.sh)"
    fi
  done < <(jq -r '.hooks | to_entries[] | .key as $e | .value[].hooks[].command | [$e, .] | @tsv' claude/settings.json)
  if [[ $(jq -r '.statusLine.command // ""' "$settings") == "$(jq -r .statusLine.command claude/settings.json)" ]]; then ok "status line"; else bad "status line isn't set: run ./setup.sh"; fi
fi
if claude/hooks/test-block-dangerous-git.sh >/dev/null 2>&1; then ok "git guard passes its test cases"; else bad "git guard fails its test cases: run make check"; fi

section "Git"
if [[ $(git config --global core.pager) == delta ]]; then ok "diffs through delta"; else bad "git doesn't use delta: run ./setup.sh"; fi
ignore=${XDG_CONFIG_HOME:-$HOME/.config}/git/ignore
for p in '**/.claude/worktrees/' '**/.claude/settings.local.json'; do
  if grep -qxF "$p" "$ignore" 2>/dev/null; then ok "global ignore: $p"; else bad "global ignore lacks $p: run ./setup.sh"; fi
done
if [[ -n $(git config --global user.email) ]]; then ok "git identity set"; else meh "git has no user.email: git config --global user.email …"; fi

section "GitHub accounts"
accounts=${XDG_CONFIG_HOME:-$HOME/.config}/gh-accounts
if ! command -v gh >/dev/null; then
  bad "gh is missing"
elif [[ ! -f $accounts ]]; then
  ok "no ~/.config/gh-accounts: gh's active account is used everywhere"
else
  while read -r owner acct _; do
    [[ -z $owner || $owner == \#* || -z $acct ]] && continue
    if gh auth token --user "$acct" >/dev/null 2>&1; then ok "$owner repos use $acct"; else bad "$owner repos need $acct, which gh isn't logged in to: gh auth login"; fi
  done <"$accounts"
fi

section "This machine"
if [[ -f $HOME/.zshrc.local ]]; then ok ".zshrc.local in your home folder is loaded (this machine's own settings)"; else ok "no .zshrc.local in your home folder (only the shared settings)"; fi
t=$(/usr/bin/time -p zsh -i -c exit 2>&1 >/dev/null | awk '/^real/ { print $2 }')
if [[ -n $t ]] && awk -v t="$t" 'BEGIN { exit !(t < 0.6) }'; then ok "zsh starts in ${t}s"; else meh "zsh takes ${t:-?}s to start (over 0.6s)"; fi

echo
if ((broken)); then
  printf '\033[31m%d broken\033[0m, %d to look at.\n' "$broken" "$look"
  exit 1
fi
printf '\033[32mAll good\033[0m (%d to look at).\n' "$look"
