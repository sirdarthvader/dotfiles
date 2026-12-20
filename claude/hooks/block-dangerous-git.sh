#!/bin/bash
# Claude Code PreToolUse (Bash) hook: refuse git commands that destroy work.
# Normal `git push` stays allowed (still goes through the permission prompt).
# Test it: make check (cases in block-dangerous-git.cases).
COMMAND=$(jq -r '.tool_input.command // empty')

# Match on the command with heredoc bodies and quoted strings taken out, so a commit message or an
# echo that only mentions "git reset --hard" isn't blocked.
CODE=$(printf '%s' "$COMMAND" | perl -0pe '
  s/<<-?\s*(["\x27]?)(\w+)\1.*?\n\s*\2\b//gs;
  s/"(?:[^"\\]|\\.)*"//gs;
  s/\x27[^\x27]*\x27//gs;')

# "git", then any global flags (-C dir, -c k=v, --no-pager ...), then the subcommand.
G='git([[:space:]]+-[^[:space:]]+([[:space:]]+[^-[:space:]][^[:space:]]*)?)*[[:space:]]+'
END='([[:space:]]|$)'

DANGEROUS_PATTERNS=(
  "${G}push[^;&|]*[[:space:]](--force[^[:space:]]*|--mirror|--delete|-[a-zA-Z]*[fd][a-zA-Z]*)${END}"
  "${G}push[^;&|]*[[:space:]][+:][^[:space:]]+" # +ref forces, :ref deletes the remote branch
  "${G}reset[^;&|]*--hard"
  "${G}clean[^;&|]*[[:space:]]-[a-zA-Z]*f"
  "${G}branch[^;&|]*[[:space:]](-D|--delete[[:space:]]+--force)"
  "${G}checkout[^;&|]*[[:space:]](--|\.|-f|--force)${END}" # throws away uncommitted changes
  "${G}stash[[:space:]]+(drop|clear)"
)

block() {
  echo "BLOCKED: '$COMMAND' is a destructive git command (matched: $1). The user has prevented you from running it; ask them to run it themselves if it is really needed." >&2
  exit 2
}

for pattern in "${DANGEROUS_PATTERNS[@]}"; do
  if printf '%s' "$CODE" | grep -qE "$pattern"; then block "$pattern"; fi
done

# git restore throws away uncommitted changes, unless it only unstages (--staged without --worktree).
while IFS= read -r restore; do
  if ! grep -qE "[[:space:]](--staged|-S)${END}" <<<"$restore" ||
    grep -qE "[[:space:]](--worktree|-W)${END}" <<<"$restore"; then
    block "git restore"
  fi
done < <(printf '%s' "$CODE" | grep -oE "${G}restore[^;&|]*")

exit 0
