# args pass through; n defaults to . (omarchy alias). With one path,
# osc7577_exec (rex/rex.zsh) reports it made absolute, which the nvim resume rule
# in rex/init.lua needs, so Rex can bring it back after a restart.
n() {
  if (( $# <= 1 )) && [[ $1 != [-+]* ]]; then
    osc7577_exec nvim "${${1:-.}:A}"
  else
    nvim "$@"
  fi
}
