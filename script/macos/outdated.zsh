#!/usr/bin/env zsh

emulate -L zsh
set -eu
set -o pipefail

source "${0:A:h}/../unix/_lib.zsh"

cd "$(repo_root)"
require_cmd nix

local tmp lock out diff
local -a inputs
inputs=(${=usage_inputs:-})
if (( ! $#inputs )) && [[ -t 0 && -t 1 ]]; then
  require_cmd fzf
  inputs=(${(f)"$(jq -r '.nodes.root.inputs | keys[]' flake.lock |
    fzf --multi --prompt='inputs> ' --header='tab: select, ctrl-a: all, ctrl-d: none' --bind=ctrl-a:select-all,ctrl-d:deselect-all)"})
fi
# nix-darwin and home-manager follow nixpkgs; bumping them apart can break their modules
if (( ${inputs[(Ie)nixpkgs]} )); then
  inputs+=(nix-darwin home-manager)
  inputs=(${(u)inputs})
fi

tmp=${$(mktemp -d):A}
trap 'rm -rf "$tmp"' EXIT
lock="$tmp/flake.lock"

nix flake update $inputs --output-lock-file "$lock"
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
  print -r -- "Run 'mise run outdated ${inputs:+$inputs }-u' to write flake.lock."
fi
