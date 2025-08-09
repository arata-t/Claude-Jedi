# 推奨コマンド

## 環境構築・セットアップ
```bash
# 環境セットアップ（既存セッション削除含む）
./setup.sh

# tmuxセッション確認
tmux list-sessions

# セッションアタッチ
tmux attach-session -t multiagent   # マルチエージェント確認
tmux attach-session -t president    # プレジデント確認
```

## Claude Code起動
```bash
# 手順1: President認証
tmux send-keys -t president 'claude' C-m

# 手順2: Multiagent一括起動
for i in {0..3}; do tmux send-keys -t multiagent:0.$i 'claude' C-m; done
```

## エージェント間通信
```bash
# 基本送信
./agent-send.sh [エージェント名] "[メッセージ]"

# 実用例
./agent-send.sh president "指示書に従って"
./agent-send.sh boss1 "Hello World プロジェクト開始指示"
./agent-send.sh worker1 "作業完了しました"

# エージェント一覧確認
./agent-send.sh --list
```

## ログ・状態確認
```bash
# 送信ログ確認
cat logs/send_log.txt

# 特定エージェントのログ
grep "boss1" logs/send_log.txt

# 完了ファイル確認
ls -la ./tmp/worker*_done.txt

# ペイン構成確認
tmux list-panes -t multiagent
tmux list-panes -t president
```

## 環境リセット
```bash
# セッション削除
tmux kill-session -t multiagent
tmux kill-session -t president

# 完了ファイル削除
rm -f ./tmp/worker*_done.txt

# 再構築（自動クリア付き）
./setup.sh
```

## デバッグ・トラブルシューティング
```bash
# tmux設定確認
tmux show-options -t multiagent -g base-index
tmux show-options -t multiagent -g pane-base-index

# プロセス確認
ps aux | grep claude

# ファイル権限確認
ls -la *.sh
chmod +x setup.sh agent-send.sh  # 実行権限付与
```