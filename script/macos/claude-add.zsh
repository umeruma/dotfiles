#!/usr/bin/env zsh
# claude-add.zsh plugin <plugin@marketplace> <owner/repo>
# claude-add.zsh mcp <name> <claude mcp add arguments…>
# Adds what is missing to Claude Code (user scope); never removes anything.

emulate -L zsh
set -eu

if ! command -v claude >/dev/null 2>&1; then
  print -u2 -r -- "claude-add: claude not found, skipped: $*"
  exit 0
fi

case ${1:-} in
  plugin)
    local id=$2 repo=$3
    if ! claude plugin marketplace list --json 2>/dev/null | jq -e --arg n "${id##*@}" 'any(.[]; .name == $n)' >/dev/null; then
      claude plugin marketplace add "$repo" || print -u2 -r -- "claude: marketplace add $repo failed"
    fi
    if ! claude plugin list --json 2>/dev/null | jq -e --arg id "$id" 'any(.[]; .id == $id)' >/dev/null; then
      claude plugin install "$id" || print -u2 -r -- "claude: installing $id failed"
    fi
    ;;
  mcp)
    local name=$2
    shift 2
    if ! jq -e --arg n "$name" '.mcpServers // {} | has($n)' ~/.claude.json >/dev/null 2>&1; then
      claude mcp add -s user "$@" || print -u2 -r -- "claude: mcp add $name failed"
    fi
    ;;
  *)
    print -u2 -r -- "usage: claude-add.zsh plugin <plugin@marketplace> <owner/repo> | mcp <name> <claude mcp add arguments…>"
    exit 2
    ;;
esac
