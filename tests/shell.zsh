set -e
source roles/zsh/files/.zsh/conf.d/functions/common.zsh
source roles/fzf/files/.zsh/conf.d/functions/fzf.zsh
source roles/zsh/files/.zsh/conf.d/aliases/common.zsh

(
  export HOME="$PWD/tests/fixtures/ssh"
  [[ $(sshls) == $'web\nweb-2\nincluded\ndb' ]]
  STRING=keep
  sshgrep INCLUDED >/dev/null
  [[ $STRING == keep ]]
  ssh() {
    if [[ $1 == -TG ]]; then print 'user normal'
    else print -rl -- "$@"; fi
  }
  [[ $(_ssh_users web) == $'normal (default)\nadmin\nops' ]]
  [[ $(_ssh_users web-2) == $'normal (default)\nops' ]]
  [[ $(HOME=$PWD/tests _ssh_users web) == 'normal (default)' ]]

  fzf() { print -r -- $'\n\nincluded' }
  [[ $(fs -a) == $'-a\n--\nincluded' ]]
  fzf() {
    if [[ $2 == '--prompt=ssh> ' ]]; then print -r -- $'we\nctrl-y\nweb'
    else command grep "^$pick"; fi
  }
  pick=admin
  [[ $(fs -p 2222) == $'-l\nadmin\n-p\n2222\n--\nweb' ]]
  pick=normal
  [[ $(fs) == $'--\nweb' ]]
  fzf() {
    case "$*" in
      *'--query=we '*) print -r -- $'we\n\nweb' ;;
      *'--prompt=ssh> '*) print -r -- $'we\nctrl-y\nweb' ;;
      *) return 130 ;;
    esac
  }
  [[ $(fs) == $'--\nweb' ]]
  fzf() { return 130 }
  if fs; then exit 1; fi
)
fzf() { return 130 }
if fda tests; then exit 1; fi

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
