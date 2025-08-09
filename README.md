# 🌟 Tmux Jedi Communication Demo

ジェダイ騎士がフォースを通じてやり取りするtmux環境のデモシステム

**📖 Read this in other languages:** [English](README-en.md)

## 🎯 デモ概要

Master → Knight → Padawans のジェダイ騎士階層システムを体感できます

### 👥 ジェダイ騎士構成

```
🌟 Master セッション (1ペイン)
└── Yoda: ジェダイマスター

⚔️ Jedi セッション (4ペイン)
├── Obi-Wan: ジェダイナイト
├── Anakin: パダワン A
├── Luke: パダワン B
└── Ashoka: パダワン C
```

## 🚀 クイックスタート

### 📦 プロジェクト内での使用（推奨）

**Claude Codeのセキュリティ制限により、プロジェクト内に必要なファイルをコピーして使用します。**

```bash
# 1. claude-jediディレクトリを任意のプロジェクトにコピー
cp -r /path/to/Claude-Jedi/claude-jedi /path/to/your/project/

# 2. プロジェクトディレクトリに移動
cd /path/to/your/project/

# 3. Jediシステムを実行（完全自動化）
./claude-jedi/setup.sh --demo
```

**含まれるファイル:**
- `claude-jedi/CLAUDE.md` - Claude Code用プロジェクト指示書
- `claude-jedi/setup.sh` - 環境構築スクリプト
- `claude-jedi/agent-send.sh` - エージェント間通信スクリプト
- `claude-jedi/instructions/` - 各ジェダイの役割指示書

### 0. 事前準備

```bash
# Claude Code認証の確認（必須）
claude --version
# または対話セッションで認証が必要な場合
# claude
```

⚠️ **重要**: setup.sh実行前に必ずClaude Code認証を完了してください。

---

## 📖 従来の使用方法（開発者向け）

### 1. tmux環境構築

⚠️ **注意**: 既存の `jedi` と `master` セッションがある場合は自動的に削除されます。

```bash
./setup.sh
```

### 2. セッションアタッチ

```bash
# ジェダイ評議会確認
tmux attach-session -t jedi

# マスター確認（別ターミナルで）
tmux attach-session -t master
```

### 3. Claude Code起動

**手順1: Master起動**
```bash
# マスター・ヨーダでClaude起動
tmux send-keys -t master 'claude' C-m
```

**手順2: Jedi一括起動**
```bash
# jediセッションを一括起動
tmux list-panes -t jedi:agents -F '#{pane_id}' | while read pane; do
    tmux send-keys -t "$pane" 'claude' C-m
done
```

### 4. デモ実行

PRESIDENTセッションで直接入力：
```
あなたはpresidentです。指示書に従って
```

## 💡 使用方法（推奨）

各プロジェクトで`claude-jedi`ディレクトリを使用する方法：

```bash
# 1. プロジェクトディレクトリに移動
cd /path/to/your/awesome-project

# 2. claude-jediディレクトリをコピー
cp -r /path/to/Claude-Jedi/claude-jedi ./

# 3. すぐに使用可能
./claude-jedi/setup.sh --demo
```

### 利用可能なオプション
- `--demo`: 完全自動化（推奨）
- `--auto-start`: tmux環境構築 + Claude起動 + デモ実行
- `--show`: セッション自動表示

### 実用例
```bash
# React プロジェクトで使用
cd ~/projects/my-react-app
cp -r ~/Claude-Jedi/claude-jedi ./
./claude-jedi/setup.sh --demo

# Python プロジェクトで使用
cd ~/projects/data-analysis
cp -r ~/Claude-Jedi/claude-jedi ./
./claude-jedi/setup.sh --demo
```

## 📜 指示書について
README.md
各ジェダイ騎士の役割別指示書：
- **Yoda (Master)**: `instructions/master.md`
- **Obi-Wan (Knight)**: `instructions/knight.md`
- **Anakin,Luke,Ashoka (Padawans)**: `instructions/padawan.md`

**Claude Code参照**: `CLAUDE.md` でシステム構造を確認

**要点:**
- **Yoda**: 「あなたはYodaです。指示書に従って」→ Obi-Wanに指示送信
- **Obi-Wan**: Yoda指示受信 → Padawans全員に指示 → 完了報告
- **Padawans**: フォースを使った修行実行 → 完了ファイル作成 → 最後の人が報告

## 🎬 期待される動作フロー

```
1. Yoda → Obi-Wan: "あなたはObi-Wanです。フォースの修行開始指示"
2. Obi-Wan → Padawans: "あなたは[Anakin/Luke/Ashoka]です。フォースの修行開始"
3. Padawans → ./tmp/ファイル作成 → 最後のPadawan → Obi-Wan: "全員修行完了しました"
4. Obi-Wan → Yoda: "全員完了しました"
```

## 🔧 手動操作

### agent-send.shを使った送信

```bash
# 基本送信
./agent-send.sh [ジェダイ名] [メッセージ]

# 例
./agent-send.sh Obi-Wan "緊急任務です"
./agent-send.sh Anakin "修行完了しました"
./agent-send.sh Yoda "最終報告です"

# ジェダイ一覧確認
./agent-send.sh --list
```

## 🧪 確認・デバッグ

### ログ確認

```bash
# 送信ログ確認
cat logs/send_log.txt

# 特定ジェダイのログ
grep "Obi-Wan" logs/send_log.txt

# 完了ファイル確認
ls -la ./tmp/padawan*_done.txt
```

### セッション状態確認

```bash
# セッション一覧
tmux list-sessions

# ペイン一覧
tmux list-panes -t jedi
tmux list-panes -t master
```

## 🔄 環境リセット

```bash
# セッション削除
tmux kill-session -t multiagent
tmux kill-session -t president

# 完了ファイル削除
rm -f ./tmp/worker*_done.txt

# 再構築（自動クリア付き）
./setup.sh
```

---

## 📄 ライセンス

このプロジェクトは[MIT License](LICENSE)の下で公開されています。

## 🤝 コントリビューション

プルリクエストやIssueでのコントリビューションを歓迎いたします！

---

🌟 **ジェダイ騎士のフォース・コミュニケーションを体感してください！** ⚔️✨
