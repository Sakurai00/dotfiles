# dotfiles

## Requirements

- Git, curl and Ansible

## Install

```bash
bash -c "$(curl -fsSL raw.github.com/Sakurai00/dotfiles/master/init.sh)"
```

```bash
cd ~/dotfiles
ansible-playbook playbook.yml -e profile=shell
```

## Components

- Shell
  - zsh: zinit, Powerlevel10k
  - fzf, eza, bat, zoxide
  - tmux: TPM
  - Vim, Neovim
- Development tools
  - Git, GitHub CLI, ghq
  - ripgrep, fd, delta, dust
  - just: mise
- Languages
  - C/C++: OS package manager
  - Python tooling: uv
  - Rust: rustup, Cargo
  - Go: mise
  - Node.js, pnpm: mise
- Kubernetes
  - kubectl, Helm, Argo CD CLI
- Diagnostics
  - dig, mtr, lsof, btop, iperf3
- AI
  - Codex CLI
- Containers
  - Docker shell settings
