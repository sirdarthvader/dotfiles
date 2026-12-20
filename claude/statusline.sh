#!/bin/bash
# Claude Code status line: model │ dir  branch │ context used (green → yellow → red) │ cost │ usage
input=$(cat)
model=$(jq -r '.model.display_name // "?"' <<<"$input")
dir=$(jq -r '.workspace.current_dir // .cwd // empty' <<<"$input")
pct=$(jq -r '.context_window.used_percentage // 0 | floor' <<<"$input")
cost=$(jq -r '.cost.total_cost_usd // empty' <<<"$input")

branch=$(git -C "$dir" branch --show-current 2>/dev/null)
# --no-optional-locks: don't take .git/index.lock (it would block your own git commands)
dirty=$([[ -n $(git --no-optional-locks -C "$dir" status --porcelain 2>/dev/null | head -1) ]] && echo "*")

# Eldritch (ghostty/themes/Eldritch): cyan, purple, green/yellow/red, dim
blue=$'\e[38;2;4;209;249m' purple=$'\e[38;2;152;122;251m' dim=$'\e[38;2;112;129;208m' reset=$'\e[0m'
if ((pct >= 80)); then ctx=$'\e[38;2;241;108;117m'
elif ((pct >= 50)); then ctx=$'\e[38;2;241;252;121m'
else ctx=$'\e[38;2;55;244;153m'; fi

line="${blue}${model}${reset} ${dim}│${reset} ${dir##*/}"
[[ -n $branch ]] && line+=" ${purple} ${branch}${dirty}${reset}"
line+=" ${dim}│${reset} ${ctx}ctx ${pct}%${reset}"
# What this conversation has cost so far (API prices). Picking one up after ~1h idle costs more.
[[ -n $cost ]] && line+=" ${dim}│${reset} $(printf '$%.2f' "$cost")"
((pct >= 80)) && line+=" ${dim}(/compact or /clear soon)${reset}"

# Plan usage: the 5-hour and weekly windows, each with the time it resets; yellow from 80%.
# Claude Code only sends rate_limits on subscription plans (Pro/Max). Without it nothing is added.
for w in "five_hour:5h:%H:%M" "seven_day:wk:%a %H:%M"; do
  IFS=: read -r key label fmt <<<"$w"
  IFS=$'\t' read -r used resets < <(jq -r --arg k "$key" '.rate_limits[$k] // empty | [(.used_percentage // 0 | floor), (.resets_at // 0)] | @tsv' <<<"$input")
  [[ -n $used ]] || continue
  if ((used >= 80)); then c=$'\e[38;2;241;252;121m'; else c=$dim; fi
  line+=" ${dim}│${reset} ${c}${label} ${used}%${reset}"
  ((resets > 0)) && line+="${dim} →$(date -r "$resets" "+$fmt")${reset}"
done
printf '%s\n' "$line"
