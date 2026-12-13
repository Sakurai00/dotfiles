# Modern Initialization (fzf >= 0.48.0)
if type fzf > /dev/null 2>&1; then
    source <(fzf --zsh)
fi

export FZF_COMPLETION_TRIGGER=','


# Default Command
# ------------
if type rg > /dev/null 2>&1; then
    export FZF_DEFAULT_COMMAND='
        rg --files --hidden --follow --glob "!{.git}/**"
'
else
    export FZF_DEFAULT_COMMAND='
        find -L . -path "./.git" -prune -o -type f -print | sed "s#^\./##"
'
fi

export FZF_DEFAULT_OPTS="
    --height 80%                    # 絞り込みウィンドウの高さをウィンドウの80%に制限する
    --layout=reverse                # 絞り込み結果を上から表示
    --border=rounded                # fzfのウィンドウを囲う
    --info=inline                   # 検索結果数をプロンプトバーに表示する
    --pointer='▶'
    --marker='✓'
    --multi                         # TABで複数選択可能に
    --bind 'change:top'             # 検索ワードを入れたときに、一番上の選択項目を再選択する
    --bind 'ctrl-/:toggle-preview'  # Ctrl+/でプレビュー表示切り替え
"


# Ctrl + R
# ------------
export FZF_CTRL_R_OPTS="
    --preview 'printf \"%s\\n\" {}'
    --preview-window up:5:hidden:wrap
"

# Ctrl + T
# ------------
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
if (( $+commands[bat] )); then
  _file_preview='bat --style=numbers --color=always --line-range=:500 -- {}'
elif (( $+commands[batcat] )); then
  _file_preview='batcat --style=numbers --color=always --line-range=:500 -- {}'
else
  _file_preview='head -n 500 -- {} | cat -n'
fi
export FZF_CTRL_T_OPTS="--preview '$_file_preview' --preview-window=right,60%,wrap"

# Alt + C
# ------------
if (( $+commands[eza] )); then
  _dir_preview='eza --tree --level=2 --all --ignore-glob=.git --color=always -- {}'
elif (( $+commands[tree] )); then
  _dir_preview='tree -C -a -L 2 -I .git -- {}'
else
  _dir_preview='ls -A -- {} | grep -vxF .git'
fi
export FZF_ALT_C_OPTS="--preview '$_dir_preview | head -200' --preview-window=right,60%,wrap"
unset _file_preview _dir_preview

# tmux
# ------------
export FZF_TMUX=1
export FZF_TMUX_OPTS="-p 80%"


# https://wonderwall.hatenablog.com/entry/2017/10/06/063000
# https://github.com/junegunn/fzf/wiki/Configuring-shell-key-bindings
# https://github.com/junegunn/fzf/wiki/Examples
