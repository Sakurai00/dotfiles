export DOTDIR="$HOME/dotfiles"
export ZDOTDIR="$HOME/.zsh"

for _dotfiles_env_file in "$ZDOTDIR"/env.d/*.zsh(N-.); do
  source "$_dotfiles_env_file"
done
unset _dotfiles_env_file
