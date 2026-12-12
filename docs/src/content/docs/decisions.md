---
title: Decisions
description: やめたもの・見送ったものと、その理由
sidebar:
  order: 8
---

試したけれどやめたもの、検討したけれど見送ったものを残す。消したものにはコメントを書く場所がないので、ここに書く。同じ提案を繰り返さないための記録。

今あるものの理由はそのファイルのコメントに、エージェント向けのルールは [AGENTS.md](https://github.com/umeruma/dotfiles/blob/main/AGENTS.md) に書く。

## Packages

- **Brewfile → `[bootstrap.packages]`（見送り）**: `brew bundle add` / `brew bundle cleanup` で追加・追跡するワークフローを残したかったので見送った。その後、macOS の Brewfile 自体を Nix に移したので、この案はもうない。
- **Brewfile → flake + nix-homebrew（macOS）**: Brewfile ではアプリと zsh の設定が別のファイルにあり、アプリを消しても alias や設定が残っていた。Nix ではツールごとのファイル（`nix/home-manager/tools/*.nix`）に、パッケージや cask と、zsh の alias・関数・設定を一緒に書ける。ファイルを消せば全部一緒に消える。nixpkgs にないアプリやドライバは nix-homebrew 経由の Homebrew で入れ、cask も各ツールのファイルの `my.casks` で宣言する。（[805e05a](https://github.com/umeruma/dotfiles/commit/805e05a)）
- **Homebrew の `cleanup = "uninstall"`（見送り）**: 宣言から消したアプリを switch で消せるが、宣言していないアプリも全部消える。dotfiles に入れずに手で入れるアプリもあるので、`"none"` のままにする。宣言から外したアプリは `brew uninstall` で消す。
- **`Brewfile.lock.json`**: Homebrew 7 から読み書きされなくなったので削除。（[3327221](https://github.com/umeruma/dotfiles/commit/3327221)）
- **herdr / Herdr（macOS・Linux）**: Rex で同じことができるので外した。Windows には Rex がないので、herdr を残している。
- **Brewfile の mise**: mise は bootstrap の途中で `curl https://mise.run | sh` で入れるので、Brewfile からは外した。（[e3e71b1](https://github.com/umeruma/dotfiles/commit/e3e71b1)）
- **`win/apps.winget`（winget DSC）**: mise 2026.9.3 で winget が `[bootstrap.packages]` に対応したので、`mise.windows.toml` に移した。Brewfile と同じく opt-in。（[5f1e66c](https://github.com/umeruma/dotfiles/commit/5f1e66c)）
- **Nix で必須アプリとその他のアプリを分ける（見送り）**: Nix 以前は、bootstrap で必須のものだけ入れ、ほかは `install-apps` で入れていた。いまは Mac が1台なので、`mise run switch` で全部入れている。必須のものだけで立ち上げたい Mac が出てきたら分ける。分け方は、GUI アプリの `tools/*.nix` を `extras/` などに移し、`darwinConfigurations` を2つ定義する（必須だけの `AME-core` と全部入りの `AME`）。`install-apps` は core から全部入りへ切り替えるコマンドとして残せる。

## Apps

- **DockDoor Pro**: Dock のカスタマイズに飽きた。ウィンドウ切り替えは AltTab で足りるので、cask をコメントアウトした。
- **Bartender**: ディスプレイを繋ぎ直したときなどに、メニューバーのアイコンが消えることがあったのでやめた。
- **Hidden Bar**: [Punkto](https://github.com/thaw-app/Thaw/releases?q=punkto)（Thaw の最小版）に替えた。Wi-Fi や時計など macOS 標準の項目も隠せるため。ディスプレイの抜き差しやスリープ復帰でもアイコンは消えなかった。Punkto には cask がまだないので、GitHub Releases の DMG から手で入れている。cask ができたら `my.casks` に入れる。
- **Slack を nixpkgs・cask から入れる**: App Store（`my.masApps`）から入れる。直接配布版は、常駐プロセスで自分のアップデートを管理しようとしてくる。cask も同じ直接配布版なので、cask では入れない。
- **Raycast を nixpkgs から入れる**: cask に戻した。Raycast は自己更新し、そのたびにデータを新しい形式へ移行する。nixpkgs の版（2.7.3.0）は cask（2.8.2.0）より古く、移行済みのデータを開けなかった。（[b28c562](https://github.com/umeruma/dotfiles/commit/b28c562)）
- **AltTab を nixpkgs から入れる**: cask にした。nixpkgs 版はソースからビルドされ、ad-hoc 署名になる。そのため画面収録の権限を何度許可しても定着せず、起動のたびにダイアログが出た。
- **Elgato Wave XLR / Wave Link**: 使うのをやめ、オーディオインターフェースを常駐アプリが不要な Zoom AMS-22 に替えた。Wave XLR は PC スイッチャーで切り替えると、色設定がおかしくなったり音量がリセットされたりした。Wave Link は OS 側で入出力を切り替えたうえで、Wave Link 上でも出力を切り替える必要があり、二度手間だった。（[3327221](https://github.com/umeruma/dotfiles/commit/3327221)）
- **AirParrot**: 作業環境が変わり、使わなくなった。
- **Hammerspoon / AutoHideMenuAppWithDeskPad**: DeskPad の起動中にメニューバーを隠すためだけに入れていた。画面共有でメニューバーが映っても気にならなくなったので外した。
- **azooKey / Mozkey**: 日本語入力は Meltype にした。英語やコードが混ざっても、IME を切り替えずにそのまま打てるため。
- **Gyazo（Windows）**: ShareX に替えた。macOS の macshot と同じく、範囲キャプチャ・番号付きの注釈・画面録画がローカルでできるため。アップロード機能は `install-apps` が `HKCU\SOFTWARE\ShareX` の `DisableUpload` で切っている。

## Deploy

- **GNU Stow**: mise の `[dotfiles]` に置き換え。リンクするものを allowlist で宣言する。（[96fcef0](https://github.com/umeruma/dotfiles/commit/96fcef0)）
- **PSDotFiles（Windows）**: `[dotfiles]` が Windows の symlink を扱えるようになったので置き換え。Developer Mode がないと mise は symlink ではなくコピーするので、Developer Mode が必須になった。（[5f1e66c](https://github.com/umeruma/dotfiles/commit/5f1e66c)）
- **`macos/defaults.sh`**: `mise.macos.toml` の `[bootstrap.macos.defaults]` に移した。（[6507146](https://github.com/umeruma/dotfiles/commit/6507146)）
- **ランタイムに書き込むディレクトリのまるごと symlink（Linux / Windows）**: 禁止。lazygit・micro・herdr などはファイル単位でリンクする。過去に移行で dangling symlink が11本出たため。macOS は `~/.config` をまるごと `home/.config` にリンクし、状態ファイルは `home/.config/.gitignore` で除外する方式に変えた（babarot/dotfiles と同じ）。
- **`~/.claude/settings.json` の追跡**: やめた。中身のほとんどは Orca・herdr・tldraw の hook や statusLine で、各ツールが自分で書き込む。プラグイン（crit、ponytail）も、ツールのドキュメントどおりに入れただけだった。追跡していると、ツールが書き換えるたびに差分が出るうえ、`/model` の `model` を外す filter と pre-commit も要った。
- **`mise run deploy`**: 削除。macOS のリンクは home-manager に移り、switch が古いリンクも消すようになった。Linux / Windows は `mise dotfiles apply`（`mise bootstrap` の手順3でも走る）を直接使い、エントリを消したときだけ `mise run clean` を先に実行する。git の hooksPath と filter は、clone ごとに `git config` する代わりに `repo.gitconfig` を `~/.gitconfig` の `includeIf` で読む。
- **`mise.dotfiles.toml` / `mise.unix.toml`**: 削除。mise は設定ファイルを足し合わせるだけで、Mac だけエントリを外すことができない。Mac に `[dotfiles]` が見えると、`mise bootstrap` が home-manager と同じ場所にリンクを張ってぶつかる。共通エントリは `mise.linux.toml` と `mise.windows.toml` に1回ずつ書く。
- **`home/.config/.gitignore` を Nix で生成する**: 採用。各ツールのファイルに `my.configIgnore = [ "gh" ];` のように書き、`dotfiles.nix` の activation で集めて書き出す。ツールのファイルを消すと ignore も一緒に消えるので、1ファイル1ライフサイクルに合う。
  - `home.file` で作ると Nix store へのシンボリックリンクになるが、git（2.32 以降）は作業ツリー内のシンボリックリンクの `.gitignore` を読まない。なので実ファイルとして書き出し、git でも管理する。手で編集しても switch で上書きされる。
  - `.git/info/exclude` に書く方法は選ばない。clone 直後は ignore が効かず、認証情報が untracked として見えてしまう。
  - home-manager の `programs.git.ignores` は使わない。グローバルな ignore（`~/.config/git/ignore`）なので、手書きの `.gitconfig` の `excludesfile` と競合し、生成物が repo 内の `home/.config/git/` にできる。ツールごとの値が集まるのはモジュールシステムのリスト連結の働きなので、自前のオプションで同じことができる。
  - tools にファイルがないアプリ（emacs、flutter など）の分は `dotfiles.nix` にまとめる。
- **switch の sudo を楽にする**: nix-darwin は system activation を root で実行するので、`mise run switch` には sudo が要る。
  - `security.pam.services.sudo_local.watchIdAuth`（pam_watchid）は入れない。システム設定で Apple Watch によるロック解除を有効にすれば、`touchIdAuth` の pam_tid だけで Apple Watch の承認が出る。
  - darwin-rebuild の sudoers NOPASSWD は入れない。flake はユーザー権限で書き換えられるので、ユーザー権限のプロセスなら何でも root を取れてしまう。
  - リモートの端末（iOS の Rex など）からは Touch ID に応答できず、待っている間の sudo は Ctrl-C も効かない。そこで `sudo /usr/bin/true` だけは Touch ID 抜きの PAM サービス（`sudo_password`）で認証させる。`mise run switch` は Mac の入力が15秒以上ないとき、先にこれを実行する。パスワードは必ず要るので NOPASSWD のような穴にはならない。

## Tasks

- **Makefile → Just → mise tasks**: Just を経由して、最終的に mise に一本化。ツールとタスクの入口が `mise` 1つになる。（[c3c91a6](https://github.com/umeruma/dotfiles/commit/c3c91a6)、[3771669](https://github.com/umeruma/dotfiles/commit/3771669)、[6b460ef](https://github.com/umeruma/dotfiles/commit/6b460ef)）
- **`mise run help`**: 削除。中身は `mise tasks` を呼ぶだけだった。
- **`mise run install-fonts`（macOS）**: `nix/home-manager/tools/fonts.nix` に移した。Moralerspace は nixpkgs から全系統を取ってくる。Windows は今もこのタスクで入れる。

## Shell

- **zplug → zinit → sheldon**: zplugなどは結局開発者も使わなくなったツールだったはず。sheldon が設定も素直に書けて安定していそうだと判断。（[5fa2b95](https://github.com/umeruma/dotfiles/commit/5fa2b95)、[71e6510](https://github.com/umeruma/dotfiles/commit/71e6510)）
- **sheldon → home-manager（macOS）**: `programs.zsh` に移した。理由は Brewfile と同じで、ツールのファイルにパッケージと zsh の設定を一緒に書けるから。プラグイン（k など）は flake の input でコミットを固定する。Linux は今も `home/.zshrc` と sheldon。（[9e3f331](https://github.com/umeruma/dotfiles/commit/9e3f331)）
- **enhancd → zoxide**: enhancd はリリースが3年前で止まっている。zoxide は `zoxide init zsh --cmd cd` で `cd` をそのまま置き換えられる。enhancd で使っていた「引数なし `cd` で履歴から fzy 選択」だけは `cdi` を fzy 版にして残した。enhancd 専用だった sheldon の `interactive` プロファイル分岐も一緒に消した。
- **pure → starship**: zsh と PowerShell で同じプロンプト設定（`home/.config/starship.toml`）を使うため。設定は omarchy の `config/starship.toml` を元に、Nerd Font なしでも出る記号に替えた。
- **omarchy の `ga` / `gd`（worktree 作成・削除）の移植（見送り）**: omarchy 版は `../repo--branch` に作る独自配置で git-wt と衝突する。同名の `ga` / `gd` は git-wt の薄いラッパーにした。

## Editor

- **Doom Emacs**: LazyVim に移行。Doom Emacs は初回のコンパイルが遅かった。Emacs には独自の操作体系もあり、すでに使っている lazygit などのツールとの相性を考えると自分には LazyVim の方が合っていた。（[635f5d9](https://github.com/umeruma/dotfiles/commit/635f5d9)）
- **nvim の Chalice アイコン → 記号表示**: Chalice は私用領域（U+E000〜E011）のグリフで、Ghostty の `font-codepoint-map` で ChaliceIcons フォントに割り当てて表示していた。この割り当てができない端末（Rex、Windows Terminal）では出ない。分類（`home/.config/nvim/file-icons.toml`）は Chalice のまま残し、各分類を2文字幅の記号（`{}` `>_` など）で出す形にして全 OS で揃えた。フォントと割り当て設定は消した。
- **[leaf](https://github.com/DeepanshuMishraa/leaf)（2026-11-14 から試用中）**: crit を TUI に替える候補。diff の行コメントを Rex のエージェントペインへ直接送れて、Rex との相性は一番いい。11-12 には、リリースがなく `cargo install` でしか入らないこと、plan.md などのドキュメントにコメントを貯められないことから見送った。11-13 にリリースと Homebrew tap が出たので入れた。ドキュメントへの保存できるコメントは今もないので、プランは diff にして `leaf diff` で開く（[editor-stack](/editor-stack)）。
- **[rex-navigator.nvim](https://github.com/baggiponte/rex-navigator.nvim) → [rex-pane-nav](https://github.com/fillin-c/rex-pane-nav)**: rex-navigator.nvim の Rex 側モジュールは ctrl-h/j/k/l を Rex 全体に割り当てるので、シェルや Claude Code など nvim 以外のペインで本来の動きをしなくなる。そこで cmd+shift+h/j/k/l で同じことをする版を書き、端のペインでタブやセッションへ移る動きも足した。人に紹介しやすいように、nvim 側も含めて rex-pane-nav として切り出した。nvim の端から Rex への引き継ぎは、Tailscale 経由のアプリだと接続先ではなく自分のサーバーの設定でキーを処理するので、ペインの owner のアプリに `client.perform` で移動させる。cmd+alt+h は macOS の「ほかを隠す」と被るので使わない。
- **Rex 拡張を `~/.local/share/rex-ext` に手で clone する → flake input でリンク**: [rex-undo](https://github.com/lakshaybhushan/rex-undo-extension)・[rex-open](https://github.com/HaydenMeloche/rex-open) は、Rex 本体に同じ機能が入るまでのつなぎとして、リポジトリの外に手で入れていた。そのため、clone と `install.sh` を実行した Mac にしか入らなかった。rex-pane-nav と同じく Nix で管理し、各 `install.sh` は実行しない。rex-undo の Claude Code SessionStart フックは入れていない。
- **NextDNS アプリ（macOS / Windows）**: 外した。tailnet の DNS を NextDNS にしてあるので、Tailscale につながっていればアプリなしでも NextDNS を通る。アプリはすべての DNS 問い合わせを横取りし、Tailscale の名前（`*.ts.net`）まで「存在しない」と返すので、Rex のホストにつながらなかった（Windows）。macOS では害はなかったが、同じく重複しているので揃えて外した。
- **[rex-open](https://github.com/HaydenMeloche/rex-open)（⌥⌘O のパス・リンクのピッカー）**: 外した。ファイルを必ず新しいペインで開くのでレイアウトが変わり、ピッカー（フロート）を閉じると Rex が右隣のペインにフォーカスを移す。どちらも設定では変えられない。画像を Quick Look で開く・フォーカスを戻すために本体のスクリプトを書き換えたが、つなぎとしては複雑すぎた。画像は `qlmanage -p` か `open` で開く。
- **[rex-durable](https://github.com/fazxes/rex-durable) → Program Resume（OSC 7577）**: Rex の再起動で Claude Code などを元の会話に戻すため、launchd agent で常駐させていた。Rex の [Program Resume](https://www.superlogical.com/rex/docs/build/program-resume) はプログラム側が戻し方を伝える仕組みで、Claude Code 2.1.300 は対応していない。Claude Code の hook と、`lg` / `n` の zsh 関数が代わりに伝えるようにしたので（[editor-stack](/editor-stack)）、二重に戻らないよう durable は外した。opencode も対応していないので、TUI プラグインで伝えている。

- **ボットのマシンをタグで各マシンの Rex だけに絞る（見送り）**: Grok Bot のクラウドマシンにタグを付け、ACL で届く先を各マシンの Rex（`tcp:443`）だけにしようとした。Rex（1.0.2-preview）は `allow_tailnet_members` を有効にしても、タグ付きの端末を「持ち主ではない」として 403 で拒否する。Grok Bot 側も `tag:grokbot` 以外のタグが付くと接続を切る。Rex は接続できれば何でも実行できるので絞れる幅も小さく、tailnet に触られて困るマシンもないため、タグなし（自分のアカウントの端末）に戻した（[gui-automation](/gui-automation)）。

## Docs

- **Fumadocs（Next.js / OpenNext）**: Nimbus（Astro）に移行。OG 画像・`/llms.txt`・検索・sitemap が標準で付くので、自前の仕組みを消せた。（[8e0325e](https://github.com/umeruma/dotfiles/commit/8e0325e)）
