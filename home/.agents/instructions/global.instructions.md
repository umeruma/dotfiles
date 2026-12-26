---
description: "Global personal preferences for all projects"
applyTo: "**"
---

- 返答はユーザーが質問した言語で行う
- 不明瞭な指示は質問して明確にする

## 作業

- Webプロジェクトの実行/ビルドは `mise run ...` を正として扱う
- git worktree の指定がない限り、基本は現在の作業ツリーで進める
- 現在の作業ツリーが main なら、その main 上で作業を続行する
- 別 worktree が必要なケースだけ、必要性を確認または提案する
- worktree は `git wt <branch>`（k1LoW/git-wt）で作り、`git worktree add` を直接使わない。リモートのブランチを見るためだけに作るときも同じ
- 置き場所は git config の `wt.basedir`（`../<repo>-wt/<branch>`）に任せる
- Mac / Windows の GUI アプリやブラウザの操作は Cua Driver（MCP `cua-driver`、なければ `cua-driver call <tool>`）を基本使い、ベンダー内蔵の Computer Use やブラウザ拡張は使わない
- Cua Driver では操作対象のウィンドウを必ず明示し、Chrome はセッションごとにバックグラウンドのウィンドウを 1 つ開いて終わったら閉じる
- コミットメッセージは、会話や直近のログが日本語でも、英語の Conventional Commits（`<type>(<scope>): <description>`）で書く

## コード設計

- 状態とロジックを分離する
- コントラクト層（API/型）を厳密に定義し、実装層は再生成可能に保つ

## コメント

- コード（特に CSS）にコメントは基本書かない
- 書くのはマジックナンバーの根拠（Figma 座標・実測値・計算式など）と、コードから読み取れない回避策の理由だけ
- 何をしているかの説明、セクション見出し、変更経緯はコメントにしない（説明は返答やレビュー返信に書く）
