set -e
source roles/zsh/files/.zsh/conf.d/functions/common.zsh
source roles/fzf/files/.zsh/conf.d/functions/fzf.zsh
source roles/zsh/files/.zsh/conf.d/aliases/common.zsh

# Feed synthetic config through awk without reading the user's SSH config.
awk() {
  command awk "$1" <<'CONFIG'
  hOsT web web-2 *.example !blocked # comment
HostName ignored
Host web db
CONFIG
}

SSH_ALT_USERS=('^web$' 'admin ops' '^web' 'ops')
[[ $(sshls) == $'web\nweb-2\ndb' ]]
[[ $(_ssh_targets | sort) == $'admin@web\ndb\nops@web\nops@web-2\nweb\nweb-2' ]]
STRING=keep
sshgrep WEB >/dev/null
[[ $STRING == keep ]]
ssh() { print -rl -- "$@" }
fzf() { command grep '^admin@web$' }
[[ $(fs -p 2222) == $'-p\n2222\n--\nadmin@web' ]]
fzf() { return 130 }
if fs || fda tests; then exit 1; fi

tmux() { : }
change=keep
tm example
[[ $change == keep ]]
[[ $(getpath) == $(print -rl -- "$path[@]") ]]

# Exercise selection and cancellation without changing a real checkout.
git() {
  case $1 in
    for-each-ref) print 'feature/example' ;;
    log) print 'abc123 example message' ;;
    switch|show) print -r -- "$*" ;;
    *) return 1 ;;
  esac
}
if fbr || flog; then exit 1; fi
fzf() { command cat }
[[ $(fbr) == 'switch -- feature/example' ]]
[[ $(flog) == 'show abc123 --' ]]
repo=$PWD
ghq() { print -rl -- "$repo/.git" "$repo" }
fzf() {
  local rows=$(command cat)
  [[ $rows == "${repo:h:t}/${repo:t}"$'\t'"$repo" ]] || return 1
  print -r -- "$rows"
}
(cd tests && fghq && [[ $PWD == "$repo" ]])
