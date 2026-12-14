# Use the zsh role as HOME and load optional role files independently.
set -e
export HOME="$PWD/roles/zsh/files"
path=(/bin /bin)
source "$HOME/.zshenv"
[[ $PATH == /bin ]]

# No mise executable or user configuration is required.
path=(/missing)
source roles/mise/files/.zsh/env.d/01_mise.zsh
[[ $PATH == /missing ]]
hash mise=/bin/false
mise() {
  case "$*" in
    'activate zsh --shims') print 'export PATH="/shims:/tools:$PATH"' ;;
    'activate zsh') print 'export PATH="/interactive:$PATH"' ;;
    *) return 1 ;;
  esac
}

source roles/mise/files/.zsh/env.d/01_mise.zsh
if [[ -o interactive ]]; then
  [[ $PATH == /missing ]]
  source roles/mise/files/.zsh/conf.d/04_mise.zsh
  [[ $path[1] == /interactive ]]
else
  source roles/mise/files/.zsh/env.d/01_mise.zsh
  [[ $PATH == /shims:/tools:/missing ]]
fi
