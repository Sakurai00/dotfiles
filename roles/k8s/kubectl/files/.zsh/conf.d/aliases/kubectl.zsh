if (( $+commands[kubectl] )); then
  alias k='kubectl'
  alias kctx='kubectl config current-context'
  alias kctxs='kubectl config get-contexts'
fi
