#!/usr/bin/env bash
# lazygit Ctrl+g: Claude writes the commit message for what is staged, you edit it in $EDITOR, then it
# commits. If a git hook stops the commit, press s to send the hook's output to this project's Claude.
# lazygit runs it through an interactive zsh (lazygit/config.yml), for your PATH and certificates.
# The Claude call is headless: no tools, not saved in history, not logged in your notes (AI_HOOKS_OFF).
set -uo pipefail

here=$(cd "$(dirname "$(readlink "${BASH_SOURCE[0]}" || echo "${BASH_SOURCE[0]}")")" && pwd)

if git diff --cached --quiet; then
  echo "Nothing is staged: stage files first (space in lazygit)."
  exit 0
fi

msg_file=$(git rev-parse --git-path AI_COMMIT_MSG)
out=$(mktemp "${TMPDIR:-/tmp}/ai-commit.XXXXXX")
trap 'rm -f "$out" "$out.err" "$out.send"' EXIT

prompt='Write the git commit message for the staged changes below. Line 1: what the change does, in the imperative mood, at most 72 characters. Then, only if the change needs explaining, a blank line and a short body wrapped at 72 columns. Follow the style of the recent commit subjects. Output only the message: no quotes, no code fences, no commentary.'

echo "Claude is writing the commit message…"
msg=$({
  echo "Recent commit subjects:"
  git log -15 --format='%s' 2>/dev/null
  echo
  echo "Staged files:"
  git diff --cached --stat
  echo
  echo "Staged diff:"
  git diff --cached --no-color --no-ext-diff | head -c 200000
} | AI_HOOKS_OFF=1 claude -p --model haiku --tools "" --no-session-persistence "$prompt" 2>"$out.err")
if [[ $? -ne 0 || -z ${msg//[[:space:]]/} ]]; then
  echo "Claude couldn't write it ($(head -c 300 "$out.err")). Write the message yourself."
  msg=""
fi
msg=$(sed -e '/^```/d' <<<"$msg") # in case it added code fences anyway

{
  printf '%s\n\n' "$msg"
  echo "# Edit the message, then save and quit to commit. An empty message, or :cq, cancels."
  echo "# Staged:"
  git diff --cached --stat | sed 's/^/#/'
} >"$msg_file"
if ! "${EDITOR:-nvim}" "$msg_file"; then
  echo "The editor quit with an error (:cq): nothing committed."
  exit 0
fi

if ! grep -qv '^[[:space:]]*\(#.*\)\{0,1\}$' "$msg_file"; then
  echo "Empty message: nothing committed."
  exit 0
fi

git commit --cleanup=strip -F "$msg_file" 2>&1 | tee "$out"
status=${PIPESTATUS[0]}
if ((status == 0)); then
  rm -f "$msg_file"
  exit 0
fi

echo
echo "The commit failed. Your message is kept in $msg_file."
read -rsn1 -p "s: send this to Claude · any other key: back to lazygit " key
echo
if [[ $key == s ]]; then
  { echo; echo "My commit failed in a git hook. Fix what it reports, but don't commit:"; echo '```'; tail -n 300 "$out"; echo '```'; } >"$out.send"
  "$here/ai-send.sh" file "$out.send" "failed commit"
fi
