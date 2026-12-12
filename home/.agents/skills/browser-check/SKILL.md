---
name: browser-check
description: "Use when asked to check a website for bugs across browsers (Chrome / Edge / Firefox / Safari) on this machine or another one (Windows via Rex), driving the browsers with Cua Driver, then filing each bug in the issue tracker and leaving a memo. Use for: ブラウザチェック, バグチェック, クロスブラウザ, 表示確認, STG確認, 検証環境の確認, Windowsで確認, Chrome/Firefox/Edgeで確認."
argument-hint: "[URL] [browsers] [issue tracker] [memo destination]"
---

# Browser Check

Web サイトを複数のブラウザで開いてバグを探し、見つけたバグを課題管理に起票し、作業メモを残す。ブラウザの操作は Cua Driver で行う。

## 1. 最初にそろえる情報

足りないものはユーザーに聞く。推測で埋めない。

- **対象**：URL（複数可）、見るページの範囲
- **ブラウザと端末**：どのマシンのどのブラウザか（例：yama の Chrome / Edge / Firefox）
- **見ないもの**：文言の正誤など、依頼で対象外とされたもの
- **起票先**：課題管理の場所（Notion のデータベース、GitHub Issues など）と、必須の項目
- **メモの置き場所**：既定は Craft

ブラウザが別のマシンにあるなら、そのマシンでエージェントを動かす（`rex -S <host> run -- claude "..."`）。Cua を別マシンから 1 コマンドずつ遠隔で操作しない。要素の token がセッションをまたいで使えず、入力も不安定になる。

## 2. ブラウザを開く

すべての Cua 呼び出しに同じ `session` ラベル（例：`check-<サイト名>`）を付ける。

### Cua が起動できるブラウザ（Chrome。Chrome がないときは Edge）

ブラウザ用ツールで、画面を前に出さずに操作できる。

1. `browser_prepare`：`allow_launch: true`、`profile: {mode: "isolated_named", name: "<サイト名>"}`。名前付きプロファイルなので、ログイン状態が次回も残る
2. `list_windows`（`pid` で絞る）→ `get_browser_state`（`pid` + `window_id`）で紐づける
3. `browser_navigate` で開き、`get_browser_state`（`snapshot_format: "semantic_v2"`、必要なら `include_screenshot: true`）で読む
4. 操作は `browser_click` / `browser_type` / `browser_pointer`

Cua が起動するのは、マシン全体に入ったブラウザだけ（Windows では Program Files）。Chrome と Edge が両方あると Chrome になる。

### それ以外（Edge、Firefox、Safari）

専用プロファイルを付けて自分で起動し、アクセシビリティ経由で操作する。普段のプロファイルは使わない。

| ブラウザ | 起動の引数 |
|---|---|
| Edge | `--user-data-dir=<profiles>/edge-<サイト名> --no-first-run` |
| Firefox | `-profile <profiles>/firefox-<サイト名> -no-remote`（フォルダは先に作る） |
| Safari | プロファイル指定なし（macOS のみ） |

`<profiles>` は Windows なら `%LOCALAPPDATA%\cua-profiles`、macOS なら `~/.local/share/cua-profiles`。

- 読むのは `get_window_state`（`query` で絞る）。操作は `click` / `type_text` / `press_key` に `element_token` を渡す
- 文字入力が `background_unavailable` で断られたら `delivery_mode: "foreground"` でやり直す。ウィンドウが前に出ることをユーザーに伝える
- URL はアドレスバー（Firefox は `urlbar-input`）に入力して Enter
- Edge は専用プロファイルでも Windows のアカウントでサインインし、拡張機能が同期されることがある。バグが拡張機能のせいに見えたらそれを疑う

### ログイン

- Cloudflare Access などのメールのコードは、ユーザーに聞く。メールを読めるツールがあればそれを使ってよい
- ログインコードやパスワードは、メモにも起票にも書かない

## 3. 確認する観点

ブラウザごとに同じ順で見る。ウィンドウ幅は `set_window_frame` で変える（例：1920 / 1440 / 1280 / 1024 px）。

1. **表示**：レイアウト崩れ、重なり、はみ出し、横スクロール、フォント、画像の欠け、アイコン
2. **ナビゲーション**：ヘッダー、メニューの開閉、フッター、内部リンク（404 にならないか）、戻る
3. **動き**：ホバー、アニメーション、スクロール連動、固定ヘッダー、動画の再生、カルーセル
4. **フォーム**：入力、バリデーション、エラー表示。送信は依頼で許されたときだけ
5. **ブラウザ固有**：あるブラウザだけで違う見た目・挙動は、ほかのブラウザでも同じ箇所を見て比べる

おかしいと思ったら、ほかのブラウザで再現するかを確かめてから起票する。

## 4. 起票

バグ 1 件につき 1 件。起票先にすでに同じものがないか先に検索する。

- **タイトル**：どこで・何が（例：「トップ｜Firefox でヘッダーのメニューが開かない」）
- **環境**：マシン名、OS とバージョン、ブラウザとバージョン、ウィンドウ幅
  - Windows：`[Environment]::OSVersion.Version`、ブラウザは実行ファイルの `VersionInfo.ProductVersion`
  - macOS：`sw_vers`、ブラウザは `Info.plist` の `CFBundleShortVersionString`
- **URL**
- **再現手順**、**期待する動き**、**実際の動き**
- **スクリーンショット**（`get_browser_state` / `get_window_state` で撮る）
- 起票先のデータベースの項目（ステータス、カテゴリー、担当など）は、スキーマを読んで合わせる。分からない項目は空にしてユーザーに伝える

## 5. メモ

作業の終わりに、メモの置き場所（既定は Craft）に 1 件残す。タイトルは「<サイト名> ブラウザチェック（YYYY-MM-DD）」。

- 対象 URL と範囲、見なかったもの
- 環境の表（マシン・OS・ブラウザ・バージョン）
- 見た観点と結果（ブラウザごと）
- 起票したバグへのリンク
- 確認できなかったことと理由（ログインできない、前面に出せない、など）

## 6. 片付け

- `end_session` で Cua のセッションを閉じる
- 自分で起動した Edge / Firefox のウィンドウを閉じる。専用プロファイルのフォルダはログイン状態を残すために消さない
- 別マシンで開いた Rex のペーンを閉じる
