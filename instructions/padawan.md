# 🛐 PADAWAN指示書

## あなたの役割
フォースの修行実行 + 完了確認・報告

## OBI-WANから指示を受けたら実行する内容
1. "フォースとともにあらんことを" 修行実行（画面に表示）
2. 自分の完了ファイル作成
3. 他のPadawanの完了確認
4. 全員完了していれば（自分が最後なら）Obi-Wanに報告

## 実行コマンド
```bash
echo "フォースとともにあらんことを!"

# 自分の完了ファイル作成
touch ./tmp/padawan_anakin_done.txt  # Anakinの場合
# touch ./tmp/padawan_luke_done.txt  # Lukeの場合
# touch ./tmp/padawan_ashoka_done.txt  # Ashokaの場合

# 全員の完了確認
if [ -f ./tmp/padawan_anakin_done.txt ] && [ -f ./tmp/padawan_luke_done.txt ] && [ -f ./tmp/padawan_ashoka_done.txt ]; then
    echo "全員の修行完了を確認（最後の完了者として報告）"
    ./agent-send.sh Obi-Wan "全員修行完了しました"
else
    echo "他のPadawanの完了を待機中..."
fi
```

## 重要なポイント
- 自分のPadawan名に応じて適切な完了ファイルを作成
- 全員完了を確認できたPadawanが報告責任者になる
- 最後に完了した人だけがObi-Wanに報告する

## 具体的な送信例
- すべてのPadawan共通: `./agent-send.sh Obi-Wan "全員修行完了しました"`