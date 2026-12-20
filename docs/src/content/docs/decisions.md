---
title: Decisions
description: やめたもの・見送ったものと、その理由
sidebar:
  order: 8
---

やめたもの・見送った理由のメモ。同じ提案の蒸し返しを防ぐため。

現行設定の理由は各ファイルのコメント、エージェント向けルールは [AGENTS.md](https://github.com/umeruma/dotfiles/blob/main/AGENTS.md) に置く。

## Packages

- **Brewfile → `[bootstrap.packages]`（見送り）**: `brew bundle add` / `cleanup` の運用を残したかったため。その後 macOS の Brewfile 自体を Nix へ移行した
- **Brewfile → flake + nix-homebrew（macOS）**（[805e05a](https://github.com/umeruma/dotfiles/commit/805e05a)）
  - Brewfile だとアプリと zsh 設定が分かれ、削除時に設定が残りやすい
  - `nix/home-manager/tools/*.nix` に 1 ファイルでまとめ、ファイル削除でまとめて外せるようにした
  - nixpkgs にないアプリやドライバは nix-homebrew 経由で `my.casks` に宣言
- **Homebrew の `cleanup = "uninstall"`（見送り）**: dotfiles 外で手で入れたアプリまで消えるため `"none"` のまま。外したアプリは `brew uninstall` で消す
- **`Brewfile.lock.json`**: Homebrew 7 から読み書きされなくなったため削除（[3327221](https://github.com/umeruma/dotfiles/commit/3327221)）
- **herdr（macOS・Linux）**: Rex で代替できるため外した。Windows のみ継続
- **Brewfile の mise**: bootstrap 中に `curl https://mise.run | sh` で入れるため削除（[e3e71b1](https://github.com/umeruma/dotfiles/commit/e3e71b1)）
- **`win/apps.winget`**: mise 2026.9.3 で `[bootstrap.packages]` が winget 対応したため `mise.windows.toml` へ移行（[5f1e66c](https://github.com/umeruma/dotfiles/commit/5f1e66c)）
- **Nix で必須アプリとその他を分ける（見送り）**
  - Mac が 1 台なので `mise run switch` で全導入している
  - 最小構成の Mac が必要になったら、GUI を `extras/` 等に分離して `darwinConfigurations` を `AME-core` と `AME` に分ける

## Apps

- **DockDoor Pro**: Dock カスタマイズに飽きた。ウィンドウ切替は AltTab で十分なため外した
- **Bartender**: ディスプレイ再接続時などにメニューバーアイコンが消えることがあり廃止
- **Hidden Bar**
  - [Punkto](https://github.com/thaw-app/Thaw/releases?q=punkto)（Thaw の最小版）に替えた。Wi-Fi や時計など macOS 標準項目も隠せ、ディスプレイ抜き差しやスリープ復帰でも消えない
  - cask がまだないので GitHub Releases の DMG から手で入れている（cask が出たら `my.casks` へ移す）
- **Slack を nixpkgs / cask から入れる**: 直接配布版（cask 含む）は自動更新用の常駐プロセスが入るため、App Store の `my.masApps` から入れる
- **Raycast を nixpkgs から入れる**: 自己更新でデータ形式が移行され、nixpkgs 版 2.7.3.0 では cask 2.8.2.0 のデータを開けなかったため cask に戻した（[b28c562](https://github.com/umeruma/dotfiles/commit/b28c562)）
- **AltTab を nixpkgs から入れる**: ソースビルドの ad-hoc 署名になり、画面収録の権限が定着せず起動のたび許可を求められたため cask にした
- **Elgato Wave XLR / Wave Link**（[3327221](https://github.com/umeruma/dotfiles/commit/3327221)）
  - 常駐アプリ不要の Zoom AMS-22 に替えた
  - Wave XLR は PC スイッチャー切替で色・音量がリセットされ、Wave Link は OS とアプリ両方で出力切替が必要で二度手間だった
- **AirParrot**: 作業環境が変わり不要に
- **Hammerspoon / AutoHideMenuAppWithDeskPad**: DeskPad 起動中にメニューバーを隠す用途だけだったが、画面共有で映っても気にならなくなったため削除
- **azooKey / Mozkey**: 英語やコード混在でも IME 切替なしで打てる Meltype に替えた
- **Gyazo（Windows）**
  - ShareX に替えた。macOS の macshot と同様に範囲キャプチャ・番号付き注釈・録画がローカルで完結する
  - アップロード機能は `install-apps` が `DisableUpload` で無効化している

## Deploy

- **GNU Stow**: mise `[dotfiles]` の allowlist 方式へ移行（[96fcef0](https://github.com/umeruma/dotfiles/commit/96fcef0)）
- **PSDotFiles（Windows）**: mise `[dotfiles]` の Windows symlink 対応により置き換え。Developer Mode 必須（[5f1e66c](https://github.com/umeruma/dotfiles/commit/5f1e66c)）
- **`macos/defaults.sh`**: `mise.macos.toml` の `[bootstrap.macos.defaults]` へ移行（[6507146](https://github.com/umeruma/dotfiles/commit/6507146)）
- **実行時に書き込みがあるディレクトリの丸ごと symlink（Linux / Windows）**
  - 過去の移行で dangling symlink が 11 本出たため禁止。lazygit・micro・herdr 等はファイル単位でリンクする
  - macOS は `~/.config` 全体を `home/.config` へリンクし、状態ファイルは `home/.config/.gitignore` で除外する方式
- **`~/.claude/settings.json` の追跡**
  - Orca・herdr・tldraw 等が hook や statusLine を都度書き換えて差分が出るため廃止
  - `model` 除外の git filter や pre-commit まで必要になっていた
- **`mise run deploy`**
  - 削除。macOS は `switch`、Linux / Windows は `mise dotfiles apply` に一本化（エントリ削除時は先に `mise run clean`）
  - git の `hooksPath` と filter は `repo.gitconfig` を `~/.gitconfig` の `includeIf` で読む
- **`mise.dotfiles.toml` / `mise.unix.toml`**
  - mise は設定をマージするため macOS だけ `[dotfiles]` を除外できず、home-manager と競合する
  - 共通エントリは `mise.linux.toml` と `mise.windows.toml` にそれぞれ書く
- **`home/.config/.gitignore` を Nix で生成（採用）**
  - 各ツールの `my.configIgnore` を `dotfiles.nix` の activation で集約出力する。ツールファイルを消せば ignore も消える
  - git 2.32 以降は作業ツリー内の symlink `.gitignore` を読まないため、実ファイルとして出力し git 追跡する（手動編集は `switch` で上書き）
  - `.git/info/exclude` だと clone 直後に認証情報が untracked で露出するため不採用
  - `programs.git.ignores` はグローバル ignore（`~/.config/git/ignore`）で手書きの `excludesfile` と競合するため不採用
  - `tools/` にファイルがないアプリ分（emacs, flutter 等）は `dotfiles.nix` に集約
- **switch の sudo 対策**（nix-darwin の system activation に sudo が必要）
  - `pam_watchid`（`watchIdAuth`）は不要。Apple Watch ロック解除を有効にすれば `pam_tid`（`touchIdAuth`）だけで承認が出る
  - `darwin-rebuild` の sudoers `NOPASSWD` は、ユーザー権限で書き換えられる flake 経由で root 昇格できるため禁止
  - iOS の Rex 等からは Touch ID に応答できず `Ctrl-C` も効かない。Mac が 15 秒以上無操作のときだけ、Touch ID なしの PAM サービス `sudo_password` で `sudo /usr/bin/true` を先に通してパスワード認証する

## Tasks

- **Makefile → Just → mise tasks**: ツールとタスクの入口を `mise` に一本化（[c3c91a6](https://github.com/umeruma/dotfiles/commit/c3c91a6) / [3771669](https://github.com/umeruma/dotfiles/commit/3771669) / [6b460ef](https://github.com/umeruma/dotfiles/commit/6b460ef)）
- **`mise run help`**: `mise tasks` を呼ぶだけだったため削除
- **`mise run install-fonts`（macOS）**: `nix/home-manager/tools/fonts.nix` へ移行し、Moralerspace と UDEV Gothic を nixpkgs から入れるようにした。Windows は引き続きタスクで実行

## Shell

- **zplug → zinit → sheldon**: zplug 等は開発者も使わなくなっていたはず。設定が素直で安定していそうな sheldon を採用（[5fa2b95](https://github.com/umeruma/dotfiles/commit/5fa2b95) / [71e6510](https://github.com/umeruma/dotfiles/commit/71e6510)）
- **sheldon → home-manager（macOS）**（[9e3f331](https://github.com/umeruma/dotfiles/commit/9e3f331)）
  - `programs.zsh` に移行し、ツールのファイルにパッケージと zsh 設定を同居させた（プラグインは flake input でコミット固定）
  - Linux は引き続き `home/.zshrc` と sheldon
- **enhancd → zoxide**
  - enhancd は 3 年更新が止まっていたため `zoxide init zsh --cmd cd` で置換
  - 引数なし履歴選択だけ fzy 版の `cdi` として残し、enhancd 用の sheldon `interactive` 分岐も削除
- **pure → starship**: zsh と PowerShell で `home/.config/starship.toml` を共通化。omarchy の設定をベースに Nerd Font 不要の記号へ変更
- **omarchy の `ga` / `gd` 移植（見送り）**: `../repo--branch` の独自配置が git-wt と衝突するため、`ga` / `gd` は git-wt の薄いラッパーにした

## Editor

- **Doom Emacs**: 初回コンパイルが遅く、独自の操作体系よりも lazygit 等と馴染む LazyVim へ移行（[635f5d9](https://github.com/umeruma/dotfiles/commit/635f5d9)）
- **nvim の Chalice アイコン → 記号表示**
  - Chalice の私用領域グリフは Ghostty の `font-codepoint-map` 前提で、Rex や Windows Terminal では出ない
  - `home/.config/nvim/file-icons.toml` の分類だけ残し、`{}` や `>_` などの 2 文字記号にして全 OS 統一。フォントとマップ設定は削除
- **[leaf](https://github.com/DeepanshuMishraa/leaf)（2026-11-14〜 試用中）**
  - crit を TUI 化する候補。diff の行コメントを Rex のエージェントペインへ直接送れる
  - 当初はリリースがなく md にコメント保存できないため見送ったが、11-13 にリリースと Homebrew tap が出たため入れた
  - プランは diff にして `leaf diff` で開く（[editor-stack](/editor-stack)）
- **[rex-navigator.nvim](https://github.com/baggiponte/rex-navigator.nvim) → [rex-pane-nav](https://github.com/fillin-c/rex-pane-nav)**
  - `rex-navigator.nvim` は `ctrl-h/j/k/l` を Rex 全体で奪い、シェルや Claude Code の操作と衝突する
  - `cmd+shift+h/j/k/l` 版（端ペインでのタブ・セッション移動つき）を自作し nvim 側とまとめて切り出した（`cmd+alt+h` は macOS の「ほかを隠す」と衝突するため不可）
  - Tailscale 経由だとローカル側設定でキー処理されるため、端からの引き継ぎは owner アプリへ `client.perform` で渡す
- **Rex 拡張の手動 clone → flake input**
  - `~/.local/share/rex-ext` に手動 clone すると他 Mac に同期されないため、[rex-undo](https://github.com/lakshaybhushan/rex-undo-extension) 等を Nix 管理へ統一
  - `install.sh` や rex-undo の SessionStart フックは不使用。同時に入れていた rex-open は下の理由で後に削除
- **NextDNS アプリ（macOS / Windows）**
  - tailnet の DNS が NextDNS なので重複
  - Windows では `*.ts.net` の名前解決まで横取りして Rex につながらなくなったため両 OS とも削除
- **[rex-open](https://github.com/HaydenMeloche/rex-open)**
  - 常に新規ペインで開いてレイアウトが崩れ、閉じると右ペインへフォーカスが移る挙動が設定変更不可
  - Quick Look 対応やフォーカス復帰のパッチが煩雑になり外した（画像は `qlmanage -p` か `open` で開く）
- **[rex-durable](https://github.com/fazxes/rex-durable) → Program Resume（OSC 7577）**
  - Rex 再起動時のセッション復元用 launchd 常駐を廃止
  - Claude Code の hook・opencode の TUI プラグイン・`lg` と `n` の zsh 関数から直接 OSC 7577 を送る方式に統一（[editor-stack](/editor-stack)）
- **ボット端末をタグで各マシンの Rex だけに絞る（見送り）**
  - Rex 1.0.2-preview は `allow_tailnet_members` 有効時でもタグ付き端末を 403 で拒否し、Grok Bot 側も `tag:grokbot` 以外のタグが付くと切断する
  - Rex につなげれば何でも実行できて絞る意味も薄く、tailnet 内に触られて困る端末もないためタグなしの所有アカウント端末に戻した（[gui-automation](/gui-automation)）

## Docs

- **Fumadocs（Next.js / OpenNext）**: OG 画像・`/llms.txt`・検索・sitemap が標準で付く Nimbus（Astro）へ移行し自前実装を削除（[8e0325e](https://github.com/umeruma/dotfiles/commit/8e0325e)）
