# ====== Load Zinit ======
if [[ ! -r $HOME/.zinit/bin/zinit.zsh ]]; then
  print -u2 'dotfiles: zinit is missing. Run the zsh role with --tags install.'
  return
fi

source "$HOME/.zinit/bin/zinit.zsh"
autoload -Uz _zinit
(( ${+_comps} )) && _comps[zinit]=_zinit
# ====== ====== ======


# ====== Load Zinit plugins ======
# Turbo Mode plugins (Delayed loading after prompt)
zinit wait'0' lucid for \
    zdharma-continuum/fast-syntax-highlighting
# ====== ====== ======
