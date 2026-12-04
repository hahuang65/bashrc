#!/usr/bin/env bash

set -euo pipefail

md_source="$(dirname "$0")/../functions/md.bash"
test_dir=$(mktemp -d)
trap 'rm -rf "$test_dir"' EXIT
file="$test_dir/example file.md"
printf '# Example\n' > "$file"

setup_md_test() {
  available='mdd glow gh'
  COLUMNS=200
  exists() { [[ " $available " == *" $1 "* ]]; }
  mdd() { printf '%s\n' mdd "$@"; }
  glow() { printf '%s\n' glow "$@"; }
  gh() {
    if [[ $* == 'extension list' ]]; then
      printf 'yusukebe/gh-markdown-preview\n'
    else
      printf '%s\n' gh "$@"
    fi
  }
  source "$md_source"
}

terminal_mode_prefers_mdd() {
  [[ $(md "$file") == "$(printf '%s\n' mdd "$file")" ]]
}

run_test() (
  setup_md_test
  "$1"
)

run_test terminal_mode_prefers_mdd

md_is_available_with_only_mdd_installed() {
  unset -f md
  available=mdd
  source "$md_source"
  [[ $(md "$file") == "$(printf '%s\n' mdd "$file")" ]]
}

run_test md_is_available_with_only_mdd_installed

terminal_mode_falls_back_to_glow_without_mdd() {
  available='glow gh'
  [[ $(md "$file") == "$(printf '%s\n' glow -w 120 -p "$file")" ]]
  COLUMNS=80
  [[ $(md "$file") == "$(printf '%s\n' glow -w 80 -p "$file")" ]]
}

run_test terminal_mode_falls_back_to_glow_without_mdd

browser_mode_still_uses_gh_when_mdd_is_installed() {
  [[ $(md --browser "$file") == "$(printf '%s\n' gh markdown-preview "$file")" ]]
}

run_test browser_mode_still_uses_gh_when_mdd_is_installed

mdd_failure_is_returned_without_running_glow() {
  mdd() { return 42; }
  local status=0 output
  output=$(md "$file") || status=$?
  [[ $status == 42 && -z $output ]]
}

run_test mdd_failure_is_returned_without_running_glow
