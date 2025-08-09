# Darwin（macOS）システムコマンド

## 基本的なUnixコマンド
このプロジェクトはDarwin（macOS）環境で動作することを前提としています。

### ファイル・ディレクトリ操作
```bash
ls -la                    # ファイル一覧（詳細、隠しファイル含む）
cd [directory]            # ディレクトリ移動
mkdir -p [path]           # ディレクトリ作成（親も含む）
rm -f [file]             # ファイル削除（強制）
chmod +x [file]          # 実行権限付与
find . -name "*.sh"      # ファイル検索
```

### テキスト処理
```bash
grep "pattern" file.txt   # パターン検索
cat file.txt             # ファイル内容表示
echo "text"              # テキスト出力
awk '{print $2}'         # テキスト列処理
sed 's/old/new/g'        # テキスト置換
```

### プロセス・システム
```bash
ps aux | grep claude     # プロセス確認
kill -TERM [pid]         # プロセス終了
date '+%Y-%m-%d %H:%M:%S' # 日時取得
sleep 0.3                # 待機
```

### tmux固有コマンド
```bash
tmux new-session -d -s name        # デタッチでセッション作成
tmux has-session -t name           # セッション存在確認
tmux kill-session -t name          # セッション削除
tmux list-sessions                 # セッション一覧
tmux list-panes -t session         # ペイン一覧
tmux send-keys -t target 'cmd' C-m # キー送信
tmux split-window -h               # 水平分割
tmux split-window -v               # 垂直分割
tmux select-pane -t id -T title    # ペインタイトル設定
```

### macOS固有の注意事項
- `2>/dev/null`: エラー出力を破棄（標準的な書き方）
- `wc -l`: 行数カウント
- Bashバージョン: デフォルトで3.x系だが、このプロジェクトは対応済み
- ファイル権限: `@` マークが拡張属性を示す（ls -la で表示）

### Git操作
```bash
git status               # 変更状況確認
git add .                # 変更ファイル追加
git commit -m "message"  # コミット
git log --oneline        # コミット履歴
```

### デバッグ・トラブルシューティング
```bash
bash -n script.sh        # 構文チェック
bash -x script.sh        # デバッグ実行
echo $?                  # 終了コード確認
which tmux               # コマンド場所確認
```