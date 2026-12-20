#!/bin/bash
# Status line:
#   Model · effort · ▰▰▱▱ ctx% │ repo/sub/dir │ branch
input=$(cat)

# One jq call for all fields (tab-separated)
IFS=$'\t' read -r model dir effort used < <(
  echo "$input" | jq -r '[
    .model.display_name // "?",
    (.workspace.current_dir // .cwd // ""),
    (.effort.level // "-"),
    (.context_window.used_percentage // -1)
  ] | @tsv'
)

R='\033[0m'
DIM='\033[38;5;245m'
SEP=$(printf ' %b│%b ' '\033[38;5;240m' "$R")
DOT=$(printf ' %b·%b ' "$DIM" "$R")

# 1234 -> 1.2k, 11234 -> 11k, 1234567 -> 1.2M
human() {
  awk -v n="$1" 'BEGIN {
    if (n < 1000) printf "%d", n
    else if (n < 10000) printf "%.1fk", n / 1000
    else if (n < 1000000) printf "%dk", n / 1000
    else printf "%.1fM", n / 1000000
  }'
}

# --- Model · effort · context bar ---
out=$(printf '%b%s%b' "$DIM" "$model" "$R")

# Effort shown only when not the default (medium)
if [ "$effort" != "-" ] && [ "$effort" != "medium" ]; then
  case "$effort" in
    low)    ec='\033[36m' ;;
    high)   ec='\033[33m' ;;
    xhigh)  ec='\033[35m' ;;
    max)    ec='\033[31m' ;;
    *)      ec='' ;;
  esac
  out+="$DOT"$(printf '%b%s%b' "$ec" "$effort" "$R")
fi

if [ "${used%%.*}" -ge 0 ] 2>/dev/null; then
  u=$(printf '%.0f' "$used")
  if   [ "$u" -ge 80 ]; then on='\033[38;5;210m'; off='\033[38;5;52m'
  elif [ "$u" -ge 50 ]; then on='\033[38;5;222m'; off='\033[38;5;58m'
  else                       on='\033[38;5;150m'; off='\033[38;5;22m'
  fi
  width=10
  filled=$(( (u * width + 50) / 100 ))
  [ "$u" -gt 0 ] && [ "$filled" -eq 0 ] && filled=1
  bar=""
  for ((i = 0; i < width; i++)); do
    # Braces matter: bash 3.2 otherwise reads █'s first byte as part of the name
    if [ "$i" -lt "$filled" ]; then bar+="${on}█"; else bar+="${off}█"; fi
  done
  out+="$DOT"$(printf '%b%b %b%s%%%b' "$bar" "$R" "$on" "$u" "$R")
fi

# --- Directory: repo-name/path/inside/repo, else ~-relative path ---
top=$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null)
if [ -n "$top" ]; then
  path="${top##*/}${dir#"$top"}"
else
  path="${dir/#$HOME/~}"
fi
out+="$SEP"$(printf '%b%s%b' "$DIM" "$path" "$R")

# --- Branch ---
branch=$(git -C "$dir" branch --show-current 2>/dev/null)
[ -n "$branch" ] && out+="$SEP"$(printf '%b%s%b' "$DIM" "$branch" "$R")

printf '%s' "$out"
