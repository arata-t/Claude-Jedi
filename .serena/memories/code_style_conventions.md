# コードスタイル・規約

## シェルスクリプト規約

### ファイル構成
- 実行可能ファイルには `#!/bin/bash` シェバン
- スクリプトファイルは実行権限付与（chmod +x）
- エラー処理: `set -e` でエラー時停止

### コメント・ドキュメント
- ファイル先頭に機能説明コメント
- 関数には使用方法のコメント
- 重要な処理ブロックには説明コメント

### 関数命名
- Snake case: `get_agent_target`, `show_usage`
- 動詞+名詞形式: `log_send`, `check_target`
- Show系: `show_usage`, `show_agents`

### エラーハンドリング
```bash
# エラー時終了設定
set -e

# 条件チェック
if ! tmux has-session -t "$session_name" 2>/dev/null; then
    echo "❌ エラーメッセージ"
    return 1
fi
```

### ログ・出力
- 色付きログ関数使用: `log_info`, `log_success`
- 絵文字による視覚的区別: 🚀, 📺, ✅, ❌
- 段階的な進捗表示

## 設定ファイル規約

### Markdownドキュメント
- 見出しレベル統一（# ## ### ####）
- 絵文字によるカテゴリ区別
- コードブロックには言語指定

### YAML設定
- インデント: 2スペース
- リスト形式でのデータ管理
- 日本語対応

## tmux規約

### セッション命名
- `president`: 単一責任者
- `multiagent`: 複数エージェント

### ペイン管理
- ウィンドウ名使用でbase-index非依存
- ペインタイトル設定: `tmux select-pane -T`
- カラープロンプト: boss1（赤）、workers（青）、president（紫）

### 動的設定取得
```bash
# base-indexの動的取得
window_index=$(tmux show-options -t "$session" -g base-index 2>/dev/null | awk '{print $2}')
window_index=${window_index:-0}  # デフォルト値設定
```