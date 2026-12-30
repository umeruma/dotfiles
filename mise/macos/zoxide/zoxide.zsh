# `cd <query>` jumps by frecency; bare `cd` / `cdi` pick from history plus dirs under $PWD with fzy.
eval "$(zoxide init zsh --cmd cd)"
cdi() {
  local dir
  dir="$({ zoxide query -l; fd -td -d 2 -a --format '{}' . "$PWD"; } | awk '!seen[$0]++' | fzy --prompt '❯ ')" || return
  __zoxide_cd "$dir"
}
cd() { if (( $# == 0 )); then cdi; else __zoxide_z "$@"; fi; }
