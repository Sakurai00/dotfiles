#!/usr/bin/env bash
set -euo pipefail

command -v git >/dev/null || { echo 'Gitをインストールしてください。' >&2; exit 1; }
command -v ansible-playbook >/dev/null || { echo 'Ansibleをインストールしてください。' >&2; exit 1; }

if [ -f "$0" ] && git -C "$(dirname "$0")" rev-parse --show-toplevel >/dev/null 2>&1; then
    cd "$(dirname "$0")"
    git pull
elif [ -d "$HOME/dotfiles" ]; then
    cd "$HOME/dotfiles"
    git pull
else
    git clone https://github.com/Sakurai00/dotfiles.git "$HOME/dotfiles"
    cd "$HOME/dotfiles"
fi
ansible-galaxy collection install -r collections/requirements.yml -p .ansible/collections
ANSIBLE_BECOME_ASK_PASS=false ansible-playbook playbook.yml --syntax-check
