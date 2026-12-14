# Roles

## 依存関係

必要なRoleは `meta/main.yml` に記載する。

```yaml
---
dependencies: [git, mise]
```

## OSパッケージのインストール

OSパッケージをインストールするRoleは、`tasks/main.yml` にパッケージ名を記載し、共通タスクを呼び出す。例えば、ripgrepの場合は次のように書く。

```yaml
---
- name: ripgrep | install
  ansible.builtin.import_tasks: "{{ shared_tasks }}/install_os_packages.yml"
  vars:
    _package_manager_packages:
      apt: [ripgrep]
      dnf: [ripgrep]
      homebrew: [ripgrep]
  tags: [install]
```

## miseツールのインストール

`meta/main.yml` で `mise` に依存させ、`tasks/main.yml` から `mise_tool.yml` を呼び出す。
`install` タグでは `mise latest --installed` で指定に合う導入済みの版を探し、未導入のツールだけをインストールする。
`link` タグでは `~/.config/mise/conf.d/<設定ファイル名>.toml` を生成する。

```yaml
- name: node
  ansible.builtin.import_tasks: "{{ shared_tasks }}/mise_tool.yml"
  vars:
    _mise_config_name: node
    _mise_tools:
      node: "24"
      pnpm: "latest"
```

## 公式インストーラの実行

mise 本体と Rust は `install_script.yml` を使う。`_installer_creates` が存在するときは処理を省略する。
インストーラは実行ごとの一時ディレクトリに取得し、終了時に片付ける。引数が不要なら `_installer_args` を省略する。

```yaml
- name: rust | install
  ansible.builtin.import_tasks: "{{ shared_tasks }}/install_script.yml"
  tags: [install]
  vars:
    _installer_url: https://sh.rustup.rs
    _installer_creates: "{{ home }}/.cargo/bin/cargo"
    _installer_args: ["-y"]
```

## 設定ファイルの配置

`files` 以下をホームディレクトリにリンクする。既存のファイルはリンクに置き換える。

```yaml
- name: fzf | link
  ansible.builtin.import_tasks: "{{ shared_tasks }}/apply_filetree.yml"
  tags: [link]
```

## zsh の読み込み順

各 Role の `files/.zsh/env.d/*.zsh` は非対話 SSH を含む全 zsh で、`files/.zsh/conf.d/*.zsh` は対話時に読み込む。順序に依存する設定にはディレクトリごとに連番を付ける。env.d では共通 PATH、非対話用の mise shims、Cargo の順に設定する。対話時は conf.d で mise を有効化する。

旧構成から更新するときは、導入済みの zsh・mise・rust Role の link をまとめて再適用する。改名前のリンクは自動削除されない。リンク先がなくなった設定は読み飛ばす。
