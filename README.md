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
ansible-playbook playbook.yml -e profile=shell,dev -e role=node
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
  - mise tasks, uv, fnox
- Individual roles
  - Neovim, zoxide, curl, wget
  - C/C++: OS package manager
  - just (legacy projects), 1password-cli (optional)
  - Rust: rustup, Cargo
  - Go: mise
  - Node.js, pnpm: mise
- Kubernetes (`k8s`)
  - kubectl, Helm, Argo CD CLI
- Diagnostics (`diagnostics`)
  - dig, mtr, lsof, btop, iperf3, dust
- AI (`ai`)
  - Codex CLI

## 共通開発環境

新規プロジェクトでは mise で共通 CLI とランタイムの版を管理し、定型操作を
`mise run <task>` にまとめる。引数解析や実行対象の選択はアプリ側に置き、
mise を経由しない直接実行も維持する。既存プロジェクトは保守時に移行する。
旧環境の just は残る。必要な端末では `-e role=just` で追加できる。

- dev は uv と fnox の依存関係から mise を導入する。Python 本体と依存は uv、
  Rust は rustup と Cargo、OS パッケージは各 OS の管理手段を使う。
- 適用前後にホームとプロジェクトで `mise ls --current --offline` と
  `uv --version` を比較する。既存の固定設定と Role の latest を重複させない。
  固定解除と更新は別作業とし、実効版が変わる場合は切り替えを止める。
- ローカル開発は標準の .venv を使う。NAS 共有時だけ UV_PROJECT_ENVIRONMENT
  を端末ローカルのプロジェクト専用パスに指定する。全プロジェクトへの固定や
  共有ツリーへの端末固有パスの保存は避ける。自動化が難しければ作業中だけ
  手動指定し、終了時に元へ戻す。Windows はこの playbook の対象外。

### NAS で共有する Python プロジェクト

同じ作業ツリーを複数の端末で使う場合は、Git 除外済みの `mise.local.toml` に
次の設定を置く。末尾の `example-project` はプロジェクトごとに異なる名前にする。
Git 管理外でも NAS 上では全端末に見えるため、各端末の環境変数から保存先を決める。

```toml
[env]
UV_PROJECT_ENVIRONMENT = "{% if os() == 'windows' %}{{ env.LOCALAPPDATA }}{% else %}{{ get_env(name='XDG_DATA_HOME', default=env.HOME ~ '/.local/share') }}{% endif %}/uv/project-envs/example-project"
```

共有先の書き込み権限と設定内容を確認し、必要に応じて各端末で
`mise trust mise.local.toml` を実行する。直接 uv を使うシェルでは mise activate
を有効にする。新しいシェルで対象へ移動し、指定先が端末ローカルの専用環境に
なること、ホームで元の状態に戻ること、再入場で再設定されることを確認する。
設定が反映されない場合は uv を実行する前に `mise config ls` と
`mise trust --show`、シェルの mise 連携を確認する。

### 1Password CLI と fnox

`ansible-playbook playbook.yml -e role=1password-cli` は任意。既存の op と
導入元を確認してから実行する。Mac は Homebrew Cask、Rocky Linux x86_64
は管理者権限で [公式の署名鍵と RPM リポジトリ](https://developer.1password.com/docs/cli/get-started/)
を登録し、対象パッケージを 1password-cli に限定する。既存の同名リポジトリが
ある場合は先に定義を照合する。dev 単独では op を導入しない。

登録・認証は本人が行う。Mac では [デスクトップ連携](https://developer.1password.com/docs/cli/app-integration/) を使う。

1. 1Password の「設定」→「開発者」で CLI 連携を有効にする。
2. macOS 27 でアカウントが見つからない場合は「システム設定」→「プライバシーとセキュリティ」→「ファイルとフォルダ」で、利用中のターミナルアプリに 1Password の共有データへのアクセスを許可する。変更後はアプリを ⌘Q で終了し、再起動する。
3. 未認証なら `op signin` でアプリの認証を承認し、`op whoami >/dev/null` の成功を確認する。Secret Key の入力を求められたら中断し、連携設定を確認する。
4. 1Password プロバイダーを `op` と定義したプロジェクトで `fnox --no-daemon provider test op` を実行する。この確認は認証までで、個別項目の取得権限は検証しない。

ヘッドレス環境では必要時だけ
信頼できる対話シェルで `eval "$(op signin)"` を使い、終了時は `op signout`
してシェルを閉じる。初回登録は [手動認証手順](https://developer.1password.com/docs/cli/sign-in-manually/)
を参照。シェル初期化で認証せず、セッションをファイルに保存しない。
SSH Agent 転送は SSH 署名用であり、op の認証は別途必要。

- fnox.toml には参照だけを定義する。ヘルプ・入力検証・オフライン処理では取得しない。
- 環境変数を要求するコマンドには `fnox exec --if-missing error -- <command>`
  で必要な参照だけを渡す。子孫プロセスへの継承に注意する。
- 選択後の個別取得はアプリから `fnox get` を呼び、標準出力をメモリ内で捕捉する。
  非ゼロ終了や空値なら停止する。秘密値・生のエラーをログや引数に出さない。
- 非対話では `--non-interactive --if-missing error` を指定し、呼び出し側で
  タイムアウトを設ける。取得できなければ後続処理を実行しない。

## Checks

Run `bash tests/check.sh` from the repository root.
