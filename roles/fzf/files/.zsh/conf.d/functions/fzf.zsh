fda() {
  local root="${1:-.}" dir
  [[ $root == -* ]] && root="./$root"
  dir=$(find "$root" -type d 2>/dev/null |
    FZF_DEFAULT_OPTS="$FZF_DEFAULT_OPTS $FZF_ALT_C_OPTS" fzf +m) || return
  [[ -n $dir ]] && builtin cd -- "$dir"
}

tm() {
  local change=attach-session session
  [[ -n $TMUX ]] && change=switch-client
  if [[ -n $1 ]]; then
    tmux "$change" -t "$1" 2>/dev/null ||
      (tmux new-session -d -s "$1" && tmux "$change" -t "$1")
    return
  fi
  session=$(tmux list-sessions -F '#{session_name}' 2>/dev/null | fzf +m --exit-0) || return
  [[ -n $session ]] && tmux "$change" -t "$session" || print 'No sessions found.'
}

fbr() {
  local branch
  branch=$(git for-each-ref --sort=-committerdate --format='%(refname:lstrip=2)' refs/heads/ |
    fzf +m --no-sort --prompt='branch> ' \
      --preview='git log --oneline --color=always -15 refs/heads/{} --' \
      --preview-window='right,60%,wrap') || return
  [[ -n $branch ]] && git switch -- "$branch"
}

flog() {
  local row
  row=$(git log -200 --no-color --format='%H %s' |
    fzf +m --no-sort --prompt='log> ' \
      --preview='git show --color=always --stat {1} --' \
      --preview-window='right,60%,wrap') || return
  [[ -n $row ]] && git show "${row%% *}" --
}

# ~/.ssh/alt-users: one host glob followed by space-separated login names.
_ssh_users() {
  setopt localoptions noextendedglob
  local host=$1 file=$HOME/.ssh/alt-users pattern names
  local -aU users

  users=("$(ssh -TG -- "$host" </dev/null | awk '$1 == "user" {print $2}')")
  [[ -n $users[1] ]] || return 1
  if [[ -r $file ]]; then
    while read -r pattern names || [[ -n $pattern ]]; do
      [[ -n $pattern && $pattern != \#* && $host == ${~pattern} ]] || continue
      names=${names%%#*}
      users+=(${=names})
    done < "$file"
  fi
  users[1]+=' (default)'
  print -rl -- "$users[@]"
}

fs() {
  local query='' result key host users choice
  while true; do
    result=$(sshls | fzf +m --prompt='ssh> ' --query="$query" --print-query --expect=ctrl-y \
      --header='Enter: Connect   Ctrl-Y: Select user' --preview-window='right,50%,wrap' \
      --preview='sh "$HOME/.zsh/ssh-preview" {}') || return
    {
      IFS= read -r query
      read -r key
      read -r host
    } <<< "$result" || return 1
    [[ $key == ctrl-y ]] || break

    users=$(_ssh_users "$host") || return
    choice=$(fzf +m --prompt="$host > " --header='Enter: Connect   Esc: Back' <<< "$users") || {
      [[ $? == 130 ]] && continue
      return 1
    }
    [[ $choice == *' (default)' ]] || set -- -l "$choice" "$@"
    break
  done
  ssh "$@" -- "$host"
}

fghq() {
  local dir selection
  # .git is a file in linked worktrees and absent in bare repositories.
  selection=$(ghq list --full-path |
    while IFS= read -r dir; do
      [[ -e "$dir/.git" ]] || continue
      printf '%s/%s\t%s\n' "${dir:h:t}" "${dir:t}" "$dir"
    done |
    fzf +m --prompt='repo> ' --delimiter=$'\t' --with-nth=1 \
      --preview='printf "%s\n\n" {2..}; git --no-optional-locks -C {2..} status -sb -uno' \
      --preview-window='right,50%,wrap') || return
  [[ -n $selection ]] && builtin cd -- "${selection#*$'\t'}"
}
