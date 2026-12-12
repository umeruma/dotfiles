---
title: GUI Automation
description: エージェントからの Mac / Windows の GUI 操作は Cua Driver に寄せる
sidebar:
  order: 5.5
---

Claude Code・Cursor・agy（Antigravity CLI）から Mac や Windows のアプリやブラウザを操作するときは、[Cua Driver](https://cua.ai/cua-driver) を基本にします。外部の bot がこの Mac 上のエージェントを呼ぶ場合も同じです。

各社のエージェントに内蔵された Computer Use は、そのベンダーの製品の中でしか使えません。ブラウザ拡張は、呼び出し元ごとにインストールと更新が必要です。Cua Driver は macOS のアクセシビリティ API でウィンドウ単位に操作するので、ユーザーの画面やポインタを奪わず、複数のエージェントが並行して使えます（参考: [u1 さんの記事](https://x.com/u1/status/2131374943254511991)）。

## 設定の場所

| 何を | どこで |
| --- | --- |
| cask `cuadriver` | [`nix/home-manager/tools/cua-driver.nix`](https://github.com/umeruma/dotfiles/blob/main/nix/home-manager/tools/cua-driver.nix) |
| Claude Code・agy への MCP 登録 | 同上。switch のとき、未登録なら `claude mcp add` / `agy mcp add` で追加する |
| Cursor の MCP 設定 | [`home/.cursor/mcp.json`](https://github.com/umeruma/dotfiles/blob/main/home/.cursor/mcp.json)（`~/.cursor/mcp.json` にリンク） |
| テレメトリーのオフ | `cua-driver.nix`。switch のとき、オンなら `cua-driver telemetry disable` を実行する |
| エージェントへの指示 | [`home/.agents/instructions/global.instructions.md`](https://github.com/umeruma/dotfiles/blob/main/home/.agents/instructions/global.instructions.md) |

MCP のコマンドは `/Applications/CuaDriver.app/Contents/MacOS/cua-driver` の絶対パスで書いています。GUI から起動した Cursor などでは、PATH に `/opt/homebrew/bin` が入っていないことがあるためです。

Cua Driver のスキルは入れていません。`cua-driver skills install` や `cua-driver connect` は `~/.agents/skills` に書き込みますが、`~/.agents` はこの repo へのリンクだからです。使い方は MCP サーバーの `get_guide` ツールから取れます。

## 新しい Mac で使う

1. `mise run switch` で cask を入れ、MCP の登録とテレメトリーのオフまで済ませる。cask を初めて入れる回は、アプリが入る前にテレメトリーの処理が走って何もしないことがある。その場合はもう一度 switch する
2. `cua-driver permissions grant` でアクセシビリティと画面収録を許可する。許可は macOS がマシンごとに管理するので、Nix では書けない
3. `cua-driver doctor` で確認し、各エージェントを再起動する

## Windows

`mise run install-apps`（単体なら `mise run install-cua-driver`）が [`script/win/install-cua-driver.ps1`](https://github.com/umeruma/dotfiles/blob/main/script/win/install-cua-driver.ps1) を実行する。

- 公式インストーラ（`irm https://cua.ai/driver/install.ps1 | iex`）で `%LOCALAPPDATA%\Programs\Cua\cua-driver\bin` に入れる。Windows では常駐（`cua-driver serve`）がないと MCP も CLI も動かないので、ログオン時に起動するタスクの登録はインストーラの初期設定のまま残す
- `cua-driver connect` は `CUA_DRIVER_NO_CONNECT=1` で止める（macOS と同じく、スキルを repo にリンクした `~/.agents` に書かせないため）
- テレメトリーをオフにし、Claude Code（`claude mcp add -s user`）と Cursor（`~/.cursor/mcp.json` に追記）に MCP を登録する。どれも未設定のときだけ
- macOS と違って、アクセシビリティなどの許可はいらない

## 運用

- 更新は `brew upgrade --cask cuadriver` で行う。`cua-driver update` は使わない（Homebrew が把握しているバージョンとずれる）
- 更新のあとで操作が効かなくなったら、`cua-driver permissions status` で許可が外れていないか確認する
- 権限モードはデフォルト（すべてのアプリへの入力を許可）のまま。絞るときは `cua-driver config` で設定する

## 外すとき

`cua-driver.nix` と `home/.cursor/mcp.json` を消して switch します。次のものは残るので、手で片付けます。

- `brew uninstall --cask cuadriver`
- `claude mcp remove -s user cua-driver`
- `agy mcp remove cua-driver`
- `global.instructions.md` の Cua Driver の 2 行
