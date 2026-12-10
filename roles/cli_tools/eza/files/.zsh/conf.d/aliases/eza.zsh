if (( $+commands[eza] )); then
  alias ls='eza -F'
  alias lt='eza -aT -I ".git|.github"'
  alias ll='eza -alF --git'
  alias llt='eza -alFT -I ".git"'
fi
