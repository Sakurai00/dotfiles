# dotfiles

## Requirements

- Git, curl and Ansible (including ansible-galaxy)

## Install

```bash
bash -c "$(curl -fsSL raw.github.com/Sakurai00/dotfiles/master/init.sh)"
```

```bash
cd ~/dotfiles
ansible-playbook playbook.yml -e profile=shell
```

Profiles are independent. With no arguments, the playbook selects `shell`.
Specify `role` alone to run individual roles and their dependencies.

```bash
ansible-playbook playbook.yml -e profile=shell,dev -e role=node,uv
ansible-playbook playbook.yml -e role=kubectl --tags kubectl_aliases
```

## Components

- Shell (`shell`)
  - Git
  - zsh: zinit, Powerlevel10k
  - fzf, eza, bat
  - tmux: TPM
  - Vim
- Development tools (`dev`)
  - GitHub CLI, ghq
  - ripgrep, fd, delta
  - just: mise
- Individual roles
  - Neovim, zoxide, curl, wget
  - C/C++: OS package manager
  - Python tooling: uv (mise)
  - Rust: rustup, Cargo
  - Go: mise
  - Node.js, pnpm: mise
- Kubernetes (`k8s`)
  - kubectl, Helm, Argo CD CLI
- Diagnostics (`diagnostics`)
  - dig, mtr, lsof, btop, iperf3, dust
- AI (`ai`)
  - Codex CLI

## Checks

Run `bash tests/check.sh` from the repository root.
