# Claude-Code-Communication プロジェクト概要

## プロジェクトの目的
Tmux Multi-Agent Communication Demo - Agent同士がやり取りするtmux環境のデモシステム

階層型指示システム（PRESIDENT → BOSS → Workers）を体感できるマルチエージェント通信のデモ環境

## エージェント構成
```
📊 PRESIDENT セッション (1ペイン)
└── PRESIDENT: プロジェクト統括責任者

📊 multiagent セッション (4ペイン)  
├── boss1: チームリーダー
├── worker1: 実行担当者A
├── worker2: 実行担当者B
└── worker3: 実行担当者C
```

## 基本フロー
1. PRESIDENT → boss1: "Hello World プロジェクト開始指示"
2. boss1 → workers: "Hello World 作業開始"  
3. workers → ./tmp/ファイル作成 → 最後のworker → boss1: "全員作業完了しました"
4. boss1 → PRESIDENT: "全員完了しました"

## 技術スタック
- **シェルスクリプト**: Bash（setup.sh, agent-send.sh）
- **セッション管理**: tmux（マルチペイン環境）
- **AI統合**: Claude Code（各エージェント）
- **設定ファイル**: Markdown指示書、YAML辞書
- **ログ管理**: テキストファイル（logs/send_log.txt）

## ディレクトリ構造
```
/
├── setup.sh                 # 環境構築スクリプト
├── agent-send.sh            # エージェント間メッセージ送信
├── CLAUDE.md                # システム構造説明
├── instructions/            # 各エージェントの指示書
│   ├── president.md
│   ├── boss.md
│   └── worker.md
├── dictionaries/            # 業務用語辞書
└── logs/                   # 送信ログ（自動生成）
```