sshls() {
  awk '
    tolower($1) == "host" {
      for (i = 2; i <= NF; i++) {
        if ($i ~ /^#/) break
        if ($i !~ /^-/ && $i !~ /[*?!]/ && !seen[$i]++) print $i
      }
    }
  ' "$HOME/.ssh/config"
}

sshgrep() {
  (( $# )) || { print -u2 'usage: sshgrep PATTERN'; return 2; }
  sshls | grep -i -- "$1"
}

# Optional pattern -> space-separated users in conf.d/local.zsh.
typeset -gA SSH_ALT_USERS
_ssh_targets() {
  local host pattern users user
  local -aU targets
  sshls | while IFS= read -r host; do
    targets=("$host")
    for pattern users in "${(@kv)SSH_ALT_USERS}"; do
      [[ $host =~ $pattern ]] || continue
      for user in ${=users}; do
        targets+=("$user@$host")
      done
    done
    print -rl -- "$targets[@]"
  done
}
