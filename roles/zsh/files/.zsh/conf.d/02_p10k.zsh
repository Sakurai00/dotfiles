(( $+functions[zinit] )) || return 0
typeset -g POWERLEVEL9K_DISABLE_CONFIGURATION_WIZARD=true
zinit ice depth=1
zinit light romkatv/powerlevel10k

source "${ZDOTDIR}/conf.d/p10k.conf"
