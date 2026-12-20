#!/usr/bin/env bash
# Run block-dangerous-git.sh against every case in block-dangerous-git.cases.
# Exit 1 if a command that should be blocked gets through, or the other way round.
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
fail=0 n=0

while IFS= read -r line; do
  [[ -z $line || $line == \#* ]] && continue
  want=${line%% *}
  cmd=$(printf '%b' "${line#* }")
  if jq -n --arg c "$cmd" '{tool_input: {command: $c}}' | "$here/block-dangerous-git.sh" 2>/dev/null; then
    got=allow
  else
    got=block
  fi
  n=$((n + 1))
  if [[ $got != "$want" ]]; then
    echo "FAIL: wanted $want, got $got: $cmd"
    fail=1
  fi
done <"$here/block-dangerous-git.cases"

((fail)) || echo "git guard: $n cases pass"
exit $fail
