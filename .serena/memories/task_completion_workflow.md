# タスク完了時のワークフロー

## 基本的な完了確認
このプロジェクトにはコンパイル・テスト・リントなどの自動チェックツールは含まれていません。
シェルスクリプトベースのデモシステムのため、以下の手動確認を実施します。

## 変更後の確認項目

### 1. スクリプトファイル修正時
```bash
# 実行権限確認
ls -la *.sh

# 実行権限付与（必要に応じて）
chmod +x setup.sh agent-send.sh

# 構文チェック
bash -n setup.sh
bash -n agent-send.sh
```

### 2. 環境セットアップテスト
```bash
# セッション削除・再作成テスト
./setup.sh

# セッション確認
tmux list-sessions
tmux list-panes -t multiagent
```

### 3. メッセージ送信テスト
```bash
# エージェント一覧確認
./agent-send.sh --list

# テスト送信
./agent-send.sh president "テストメッセージ"

# ログ確認
cat logs/send_log.txt
```

### 4. 指示書修正時
```bash
# 指示書ファイル確認
ls -la instructions/

# Markdownファイルの基本構文確認
# （手動でファイル内容を確認）
```

## デモ動作テスト手順
1. `./setup.sh` で環境構築
2. Claude Code起動（president → multiagent）
3. president で「あなたはpresidentです。指示書に従って」実行
4. 各エージェントの動作確認
5. 完了ファイル確認: `ls ./tmp/worker*_done.txt`

## トラブルシューティング
- tmuxセッションの重複エラー → `tmux kill-session` で削除
- ペイン構成エラー → base-index設定確認
- Claude Code接続エラー → セッション再作成

## 完了の判断基準
- [ ] スクリプトが正常実行できる
- [ ] tmuxセッション・ペインが正しく作成される
- [ ] agent-send.shでメッセージ送信ができる
- [ ] ログファイルが正しく記録される
- [ ] デモフローが最後まで動作する