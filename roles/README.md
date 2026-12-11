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

`tasks/main.yml` に設定ファイル名とツールを記載し、共通タスクを呼び出す。

```yaml
- name: eza
  vars:
    _mise_config_name: eza
    _mise_tools:
      eza: "latest"
  block:
    - name: Install
      ansible.builtin.import_tasks: "{{ shared_tasks }}/install_mise_tool.yml"
      tags: [install]

    - name: Configure
      ansible.builtin.import_tasks: "{{ shared_tasks }}/configure_mise_tool.yml"
      tags: [link]
```

## 設定ファイルの配置

`files` 以下をホームディレクトリにリンクする。既存のファイルはリンクに置き換える。

```yaml
- name: fzf | link
  ansible.builtin.import_tasks: "{{ shared_tasks }}/apply_filetree.yml"
  tags: [link]
```
