# --- Core Shell ---
alias sudo='sudo '
alias cpi='cp -i'
alias mvi='mv -i'
alias rmi='rm -i'
alias his='history'
alias relogin='exec $SHELL -l'

# --- Package Manager ---
if (( $+commands[apt-fast] )); then
    alias apt='apt-fast'
fi

# --- Custom Shortcuts ---
alias getpath='echo $PATH | sed -e "s/:/\n/g"'
