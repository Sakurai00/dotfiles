sshls() {
  # Expand Include globs without executing zsh glob qualifiers.
  setopt localoptions nobareglobqual noextendedglob nullglob
  local -A visited
  _ssh_read_hosts "$HOME/.ssh/config" | awk '!seen[$0]++'
}

sshgrep() {
  (( $# )) || { print -u2 'usage: sshgrep PATTERN'; return 2; }
  sshls | grep -i -- "$1"
}

_ssh_read_hosts() {
  local file=${1:A} key values item child
  [[ -z ${visited[$file]} ]] || return 0
  visited[$file]=1

  while read -r key values || [[ -n $key ]]; do
    values=${values%%#*}
    case ${key:l} in
      host)
        for item in ${=values}; do
          [[ $item == -* || $item == *[\*\?\!]* ]] && continue
          print -r -- "$item"
        done ;;
      include)
        for item in ${=values}; do
          case $item in
            /*) ;;
            '~/'*) item="$HOME/${item#\~/}" ;;
            *) item="$HOME/.ssh/$item" ;;
          esac
          for child in ${~item}; do _ssh_read_hosts "$child"; done
        done ;;
    esac
  done < "$file"
}
