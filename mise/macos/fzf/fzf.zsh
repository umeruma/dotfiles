export FZF_DEFAULT_OPTS="--color=16 --layout=reverse --border --height=80%"

# ff: pick a file with a bat preview. eff: open the pick in $EDITOR. (omarchy aliases)
ff() { fzf --preview 'bat --style=numbers --color=always {}' "$@"; }
eff() { local f; f="$(ff)" && [[ -n "$f" ]] && "$EDITOR" "$f"; }
