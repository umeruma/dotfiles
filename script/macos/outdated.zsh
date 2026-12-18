#!/usr/bin/env zsh

emulate -L zsh
set -eu
set -o pipefail

source "${0:A:h}/../unix/_lib.zsh"

cd "$(repo_root)"
require_cmd nix

local tmp lock out diff
tmp=${$(mktemp -d):A}
trap 'rm -rf "$tmp"' EXIT
lock="$tmp/flake.lock"

nix flake update ${=usage_inputs:-} --output-lock-file "$lock"
out=$(nix build .#darwinConfigurations.AME.system --reference-lock-file "$lock" --no-link --print-out-paths)
diff=$(nix store diff-closures /run/current-system "$out")

if [[ -z $diff ]]; then
  print -r -- "All Nix packages are up to date."
  exit 0
fi
print -r -- "$diff"

if [[ ${usage_upgrade:-false} == true ]]; then
  cp "$lock" flake.lock
  print -r -- "flake.lock updated. Apply with: mise run switch"
else
  print -r -- "Run 'mise run outdated ${usage_inputs:+$usage_inputs }-u' to write flake.lock."
fi
