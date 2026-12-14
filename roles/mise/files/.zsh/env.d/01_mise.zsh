if [[ ! -o interactive ]] && (( $+commands[mise] )); then
  eval "$(mise activate zsh --shims)"
fi
