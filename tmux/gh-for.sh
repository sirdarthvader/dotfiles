#!/usr/bin/env bash
# Run gh as the right GitHub account for a repo. gh uses one active account at a time; this picks the
# account from the repo's owner instead, so work and personal repos both work side by side.
# The mapping is machine-local, not in this repo: ${XDG_CONFIG_HOME:-~/.config}/gh-accounts, one
# "<owner> <account>" per line, where <owner> may be a glob (my-company-*). # starts a comment.
# With no file, or no line for the owner, gh's active account is used as usual.
# usage: gh-for.sh <dir> <gh args...>   run gh in <dir>
#        gh-for.sh --account <dir>      print the account for <dir> (nothing when there is no rule)
set -euo pipefail

accounts=${XDG_CONFIG_HOME:-$HOME/.config}/gh-accounts

account_for() {
  local url owner pattern acct
  [[ -f $accounts ]] || return 0
  url=$(git -C "$1" remote get-url origin 2>/dev/null) || return 0
  [[ $url == *github.com[:/]* ]] || return 0
  owner=${url#*github.com[:/]}
  owner=${owner%%/*}
  while read -r pattern acct _; do
    [[ -z $pattern || $pattern == \#* || -z $acct ]] && continue
    # shellcheck disable=SC2053 # the owner is matched as a glob on purpose
    if [[ $owner == $pattern ]]; then
      echo "$acct"
      return 0
    fi
  done <"$accounts"
}

if [[ ${1:-} == --account ]]; then
  account_for "${2:-.}"
  exit 0
fi

dir=${1:?usage: gh-for.sh <dir> <gh args...>}
shift
cd "$dir"
acct=$(account_for .)
if [[ -n $acct ]]; then
  GH_TOKEN=$(gh auth token --user "$acct") || { echo "gh-for: no token for account $acct (gh auth login)" >&2; exit 1; }
  export GH_TOKEN
fi
exec gh "$@"
