---
title: IME Switching
description: "US 配列での日英 IME 切替設定（macOS: Karabiner / Windows: kanata）"
sidebar:
  order: 1
---

## 方針

US（ANSI）配列の [キーボード](/setup-hard/) には英数・かなキーがないため、両 OS とも修飾キーの単押しに IME 切り替えを割り当てている。

| 操作 | macOS | Windows |
| --- | --- | --- |
| **左 ⌘ / 左 Win 単押し** | 英数 | English (US) IME |
| **右 ⌘ / 右 Win 単押し** | かな | 日本語 IME + かな ON |
| 長押し・同時押し | 通常の修飾キー | 通常の Win キー |

`Win+Space` のようなトグルではなく言語を直接指定するため、現在の IME 状態を意識せず押せる。

## macOS: Karabiner-Elements

[Karabiner-Elements](https://karabiner-elements.pqrs.org/) の設定ファイルは [`home/.config/karabiner/karabiner.json`](https://github.com/umeruma/dotfiles/blob/main/home/.config/karabiner/karabiner.json)。

公式の [complex modifications ルール集](https://ke-complex-modifications.pqrs.org/#japanese)「For Japanese」のルールをインポートして使っている。

- ルール名: **コマンドキーを単体で押したときに、英数・かなキーを送信する。（左コマンドキーは英数、右コマンドキーはかな） (rev 3)**
- 定義ファイル: [`assets/complex_modifications/`](https://github.com/umeruma/dotfiles/blob/main/home/.config/karabiner/assets/complex_modifications/1731064377.json)
- 左 ⌘ 単押し → `japanese_eisuu` / 右 ⌘ 単押し → `japanese_kana`
- `to_if_held_down_threshold_milliseconds: 100`、`lazy: true`（他キー併用時は即座に通常の ⌘）
- その他: `caps_lock` → `left_control`、特定デバイス ID で Command / Option 入替、`virtual_hid_keyboard` は `ansi`

本体は `nix/home-manager/tools/apps/karabiner.nix` の cask。

設定は `~/.config` 全体リンク経由で読み（[How it works](/overview#how-it-works)）、`automatic_backups` は `my.configIgnore` で除外している。

## Windows: kanata

[kanata](https://github.com/jtroo/kanata)（`winget:jtroo.kanata_gui`）で Win キーの tap-hold を設定している。

設定ファイルは [`home-win/Documents/kanata/kanata.kbd`](https://github.com/umeruma/dotfiles/blob/main/home-win/Documents/kanata/kanata.kbd)。

- **左 Win 単押し**: `Alt+Shift+2` → English (US) IME
- **右 Win 単押し**: `Alt+Shift+1` → 日本語 IME、50ms 後にかなキー（scan code 22）で IME ON
- `tap-hold-press` により他キー押下と同時に通常の Win キーへ確定するため、`Win+S` 等が誤爆しない

OS 側の言語ホットキー登録と自動起動設定は [Windows: Input language hot keys](/windows/#input-language-hot-keys-required) を参照。

- 左 Win を「日本語 IME のまま直接入力」にする場合は `kanata.kbd` で `@lwin-jp` に差し替える
- Blender の Script Editor 等、一部アプリでは kanata のマップが効かない場合がある
