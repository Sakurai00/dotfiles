#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

bash -n init.sh
sh -n roles/fzf/files/.zsh/ssh-preview
while IFS= read -r file; do
  zsh -fn "$file"
done < <(find roles -type f \( -name '*.zsh' -o -name .zshrc -o -name .zshenv -o -name p10k.conf \))
# Interactive zsh can report errors even when the final pipeline succeeds.
check_zsh() {
  local output
  if ! output=$(zsh "$@" 2>&1) || [[ -n $output ]]; then
    printf '%s\n' "$output" >&2
    exit 1
  fi
}
check_zsh -f tests/env.zsh
check_zsh -fic 'source tests/env.zsh'
check_zsh -fic 'source tests/shell.zsh'

export ANSIBLE_BECOME_ASK_PASS=false
ansible-playbook playbook.yml --syntax-check

# Load the play's real variables without executing any roles.
python3 - <<'PY'
from pathlib import Path
import subprocess
import yaml

variables = yaml.safe_load(Path('playbook.yml').read_text())[0]['vars']
cases = [
    ({}, 'git zsh tmux vim fzf eza bat'),
    ({'profile': 'dev'}, 'gh ghq ripgrep fd delta uv fnox'),
    ({'profile': 'diagnostics'}, 'dig mtr lsof btop iperf3 dust'),
    ({'role': 'node, uv'}, 'node uv'),
    ({'role': 'just, 1password-cli'}, 'just 1password-cli'),
    ({'profile': 'dev', 'role': 'uv, fnox'}, 'gh ghq ripgrep fd delta uv fnox'),
    ({'profile': 'ai, k8s', 'role': 'helm, node'}, 'codex kubectl helm argocd node'),
]
tasks = [dict(name='Check profile selection', vars=params,
              **{'ansible.builtin.assert': {'that': [f"selected_roles == {expected.split()!r}"]}})
         for params, expected in cases]
play = [dict(hosts='localhost', gather_facts=False, vars=variables, tasks=tasks)]
subprocess.run(['ansible-playbook', '/dev/stdin'], input=yaml.safe_dump(play), text=True, check=True)
PY
