if (( $+commands[dircolors] )); then
  eval "$(dircolors -b ~/.zsh/.dircolors)"
elif (( $+commands[gdircolors] )); then
  eval "$(gdircolors -b ~/.zsh/.dircolors)"
fi
