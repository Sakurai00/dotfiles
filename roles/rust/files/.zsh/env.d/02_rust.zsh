# Prefer tools installed by mise or the OS over old cargo install copies.
if [[ -d $HOME/.cargo/bin ]]; then
  path=("${(@)path:#$HOME/.cargo/bin}" "$HOME/.cargo/bin")
fi
