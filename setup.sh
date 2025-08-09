#!/bin/bash

# ========================================
# 🌟 Jedi Communication Demo 環境構築
# ========================================
# Master → Knight → Padawans の階層システムを
# tmux環境で構築し、Claude Codeで実行する
# ========================================

set -e  # エラー時に停止

# ========================================
# 初期設定
# ========================================

# オプションのデフォルト値
AUTO_START=false      # Claude自動起動
SHOW_SESSIONS=false   # セッション自動表示
DEMO_MODE=false       # 完全自動化モード
KEEP_TOOLS=false      # ツールファイル保持

# Jediシステムディレクトリの特定
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
JEDI_SYSTEM_DIR="$SCRIPT_DIR"

# ========================================
# ヘルプ表示
# ========================================
show_help() {
    echo "🌟 Jedi Communication Demo 環境構築"
    echo ""
    echo "使用方法:"
    echo "  ./setup.sh [オプション]"
    echo ""
    echo "オプション:"
    echo "  --auto-start    tmux環境構築後、Claude Code起動とデモ実行まで自動化"
    echo "  --show          自動実行後にjedi/masterセッションを自動表示"
    echo "  --demo          完全自動化（--auto-start --showの組み合わせ）"
    echo "  --keep-tools    コピーしたツールファイルを保持（デフォルトは自動削除）"
    echo "  --help, -h      このヘルプを表示"
    echo ""
    echo "例:"
    echo "  ./setup.sh                    # 基本のtmux環境のみ構築"
    echo "  ./setup.sh --demo             # 完全自動化（推奨）"
    echo "  ./setup.sh --demo --keep-tools # 完全自動化 + ツールファイル保持"
}

# ========================================
# オプション解析
# ========================================
while [[ $# -gt 0 ]]; do
    case $1 in
        --auto-start)
            AUTO_START=true
            shift
            ;;
        --show)
            SHOW_SESSIONS=true
            shift
            ;;
        --demo)
            DEMO_MODE=true
            AUTO_START=true
            SHOW_SESSIONS=true
            shift
            ;;
        --keep-tools)
            KEEP_TOOLS=true
            shift
            ;;
        --help|-h)
            show_help
            exit 0
            ;;
        *)
            echo "❌ 不明なオプション: $1"
            echo "詳細は --help を参照してください"
            exit 1
            ;;
    esac
done

# ========================================
# ログ関数
# ========================================
log_info() {
    echo -e "\033[1;32m[INFO]\033[0m $1"
}

log_success() {
    echo -e "\033[1;34m[SUCCESS]\033[0m $1"
}

log_warning() {
    echo -e "\033[1;33m[WARNING]\033[0m $1"
}

# ========================================
# Claude Code認証チェック
# ========================================
check_claude_auth() {
    log_info "Claude Code認証状態を確認中..."

    if timeout 5 claude --version >/dev/null 2>&1; then
        log_success "Claude Code認証済みを確認"
        return 0
    else
        log_warning "Claude Code初回認証が必要です"
        return 1
    fi
}

# ========================================
# セッション自動表示（iTerm/Terminal）
# ========================================
show_sessions_auto() {
    log_info "🖥️  セッション自動表示開始..."

    if command -v osascript >/dev/null 2>&1; then
        # macOS: iTerm2優先、なければTerminal.app
        if [ -d "/Applications/iTerm.app" ] || pgrep -f "iTerm" > /dev/null; then
            # iTerm2を使用
            osascript -e 'tell application "iTerm"
                activate
                set mywindow to (create window with default profile)
                tell current session of mywindow
                    write text "tmux attach-session -t jedi"
                end tell
                tell mywindow
                    set mytab to (create tab with default profile)
                end tell
                tell current session of mytab
                    write text "tmux attach-session -t master"
                end tell
            end tell' &
            log_success "✅ iTerm2でセッション表示を開始"
        else
            # Terminal.appを使用
            osascript -e 'tell application "Terminal"
                do script "tmux attach-session -t jedi"
                delay 1
                do script "tmux attach-session -t master"
            end tell' &
            log_success "✅ Terminalでセッション表示を開始"
        fi
    else
        # Linux: tmuxで分割表示
        if [[ -n "$TMUX" ]]; then
            tmux split-window -h "tmux attach-session -t jedi"
            tmux split-window -v "tmux attach-session -t master"
            log_success "✅ tmuxで分割表示を開始"
        else
            log_warning "手動でセッション確認してください:"
            echo "  tmux attach-session -t jedi    # ジェダイ評議会"
            echo "  tmux attach-session -t master  # マスター"
        fi
    fi
}

# ========================================
# メイン処理開始
# ========================================
echo "🌟 Jedi Communication Demo 環境構築"
echo "=========================================="
echo ""

# ========================================
# STEP 1: 既存セッションクリーンアップ
# ========================================
log_info "🧹 既存セッションクリーンアップ開始..."

# 既存のtmuxセッション削除
tmux kill-session -t jedi 2>/dev/null && log_info "jediセッション削除完了" || log_info "jediセッションは存在しませんでした"
tmux kill-session -t master 2>/dev/null && log_info "masterセッション削除完了" || log_info "masterセッションは存在しませんでした"

# 完了ファイルクリア
mkdir -p ./tmp
rm -f ./tmp/padawan*_done.txt 2>/dev/null && log_info "既存の完了ファイルをクリア" || log_info "完了ファイルは存在しませんでした"

log_success "✅ クリーンアップ完了"
echo ""

# ========================================
# STEP 2: jediセッション作成（4ペイン）
# ========================================
log_info "⚔️ jediセッション作成開始 (4ペイン)..."

# tmuxセッション作成
log_info "セッション作成中..."
tmux new-session -d -s jedi -n "agents"

# セッション作成の確認
if ! tmux has-session -t jedi 2>/dev/null; then
    echo "❌ エラー: jediセッションの作成に失敗しました"
    exit 1
fi

# 2x2グリッドレイアウト作成
log_info "2x2グリッド作成中..."

# 水平分割 → 左右2ペイン
tmux split-window -h -t "jedi:agents"

# 左側を垂直分割 → 左上・左下
tmux select-pane -t "jedi:agents" -L
tmux split-window -v

# 右側を垂直分割 → 右上・右下
tmux select-pane -t "jedi:agents" -R
tmux split-window -v

# ペイン数確認
PANE_COUNT=$(tmux list-panes -t "jedi:agents" | wc -l)
log_info "作成されたペイン数: $PANE_COUNT"

if [ "$PANE_COUNT" -ne 4 ]; then
    echo "❌ エラー: 期待されるペイン数(4)と異なります: $PANE_COUNT"
    exit 1
fi

# ペインID取得とセットアップ
PANE_IDS=($(tmux list-panes -t "jedi:agents" -F "#{pane_id}" | sort))
PANE_TITLES=("Obi-Wan" "Anakin" "Luke" "Ashoka")

log_info "ペインセットアップ中..."
for i in {0..3}; do
    PANE_ID="${PANE_IDS[$i]}"
    TITLE="${PANE_TITLES[$i]}"

    # ペインタイトル設定
    tmux select-pane -t "$PANE_ID" -T "$TITLE"

    # 作業ディレクトリ設定
    tmux send-keys -t "$PANE_ID" "cd $(pwd)" C-m

    # カラープロンプト設定
    if [ $i -eq 0 ]; then
        # Obi-Wan: 緑色（ジェダイナイト）
        tmux send-keys -t "$PANE_ID" "export PS1='(\[\033[1;32m\]${TITLE}\[\033[0m\]) \[\033[1;36m\]\w\[\033[0m\]\$ '" C-m
    else
        # Padawans: 青色
        tmux send-keys -t "$PANE_ID" "export PS1='(\[\033[1;34m\]${TITLE}\[\033[0m\]) \[\033[1;32m\]\w\[\033[0m\]\$ '" C-m
    fi

    # ウェルカムメッセージ
    tmux send-keys -t "$PANE_ID" "echo '=== ${TITLE} ジェダイ ==='" C-m
done

log_success "✅ jediセッション作成完了"
echo ""

# ========================================
# STEP 3: masterセッション作成（1ペイン）
# ========================================
log_info "🌟 masterセッション作成開始..."

tmux new-session -d -s master
tmux send-keys -t master "cd $(pwd)" C-m
tmux send-keys -t master "export PS1='(\[\033[1;35m\]YODA\[\033[0m\]) \[\033[1;32m\]\w\[\033[0m\]\$ '" C-m
tmux send-keys -t master "echo '=== MASTER YODA セッション ==='" C-m

log_success "✅ masterセッション作成完了"
echo ""

# ========================================
# STEP 4: 環境確認
# ========================================
log_info "🔍 環境確認中..."

echo ""
echo "📊 セットアップ結果:"
echo "==================="
echo "📺 Tmux Sessions:"
tmux list-sessions
echo ""
echo "📋 ペイン構成:"
echo "  jediセッション（4ペイン）:"
tmux list-panes -t "jedi:agents" -F "    Pane #{pane_id}: #{pane_title}"
echo ""
echo "  masterセッション（1ペイン）:"
echo "    Pane: YODA (ジェダイマスター)"

echo ""
log_success "🎉 Demo環境セットアップ完了！"
echo ""

# ========================================
# 手動操作ガイド（自動化オプションなしの場合）
# ========================================
if [ "$AUTO_START" = false ]; then
    echo "📋 次のステップ（手動操作）:"
    echo "  1. 🔗 セッションアタッチ:"
    echo "     tmux attach-session -t jedi      # ジェダイ評議会確認"
    echo "     tmux attach-session -t master    # マスター確認"
    echo ""
    echo "  2. 🌟 Claude Code起動:"
    echo "     # Master起動"
    echo "     tmux send-keys -t master 'claude --dangerously-skip-permissions' C-m"
    echo "     # Jedi一括起動"
    echo "     tmux list-panes -t jedi:agents -F '#{pane_id}' | while read pane; do"
    echo "         tmux send-keys -t \"\$pane\" 'claude --dangerously-skip-permissions' C-m"
    echo "     done"
    echo ""
    echo "  3. 🎯 デモ実行: MASTERに「あなたはYodaです。指示書に従って」と入力"
fi

echo ""
echo "📜 指示書確認:"
echo "     YODA: instructions/master.md"
echo "     Obi-Wan: instructions/knight.md"
echo "     Anakin,Luke,Ashoka: instructions/padawan.md"

# ========================================
# 自動化処理（--auto-startオプション時）
# ========================================
if [ "$AUTO_START" = true ]; then
    echo ""
    log_info "🚀 自動化オプションが有効です..."
    echo ""

    # ========================================
    # STEP 5: Claude Code自動起動
    # ========================================
    log_info "🤖 STEP 5: Claude Code自動起動開始..."

    # 認証状態に応じた待機時間設定
    if check_claude_auth; then
        WAIT_TIME=3
        log_info "認証済み - 高速起動モード"
    else
        WAIT_TIME=3
        log_info "初回認証が必要 - 認証を許可してください"
    fi

    # Master起動
    log_info "Master Yoda でClaude起動..."
    tmux send-keys -t master 'claude --dangerously-skip-permissions' C-m

    # 待機
    for i in $(seq $WAIT_TIME -1 1); do
        echo -ne "\r⏳ Claude起動中... $i 秒"
        sleep 1
    done
    echo -ne "\r✅ 待機完了             \n"

    # Jedi各ペインでClaude起動
    log_info "Jediセッション各ペインでClaude起動..."
    PANE_IDS=($(tmux list-panes -t "jedi:agents" -F "#{pane_id}"))
    PANE_NAMES=("Obi-Wan" "Anakin" "Luke" "Ashoka")

    for i in {0..3}; do
        PANE_ID="${PANE_IDS[$i]}"
        PANE_NAME="${PANE_NAMES[$i]}"

        log_info "Claude起動: $PANE_NAME"
        tmux send-keys -t "$PANE_ID" 'claude --dangerously-skip-permissions' C-m
        sleep 2
    done

    log_success "✅ Claude Code起動完了"
    echo ""

    # Claude初期化待機
    log_info "Claude Code初期化待機中..."
    for i in {5..1}; do
        echo -ne "\r⏳ Claude初期化待機... $i 秒"
        sleep 1
    done
    echo -ne "\r✅ Claude初期化完了       \n"
    echo ""

    # ========================================
    # STEP 6: ツールファイルコピー
    # ========================================
    log_info "🛠️ Jediツールファイルコピー開始..."

    # agent-send.shをコピー
    if [ -f "$JEDI_SYSTEM_DIR/agent-send.sh" ]; then
        cp "$JEDI_SYSTEM_DIR/agent-send.sh" "$(pwd)/agent-send.sh"
        chmod +x "$(pwd)/agent-send.sh"
        log_success "✅ agent-send.sh をコピー完了"
    fi

    # 指示書ファイルをコピー
    mkdir -p "$(pwd)/instructions"
    if [ -d "$JEDI_SYSTEM_DIR/instructions" ]; then
        cp -r "$JEDI_SYSTEM_DIR/instructions/"* "$(pwd)/instructions/"
        log_success "✅ 指示書ファイルをコピー完了"
    fi

    echo ""

    # ========================================
    # STEP 7: 指示書ファイル読み込み
    # ========================================
    log_info "📜 指示書ファイル読み込み開始..."

    # Master Yoda
    log_info "Master Yoda に環境変数設定と指示書ファイル送信..."
    tmux send-keys -t master "export JEDI_SYSTEM_PATH='$(pwd)'" C-m
    sleep 1
    tmux send-keys -t master "/read $(pwd)/instructions/master.md" C-m
    sleep 3
    tmux send-keys -t master "" C-m  # 実行完了状態にする
    sleep 1

    # Jedi各ペイン
    PANE_IDS=($(tmux list-panes -t "jedi:agents" -F "#{pane_id}"))
    INSTRUCTION_FILES=("knight.md" "padawan.md" "padawan.md" "padawan.md")

    for i in {0..3}; do
        PANE_ID="${PANE_IDS[$i]}"
        PANE_NAME="${PANE_NAMES[$i]}"
        INSTRUCTION_FILE="${INSTRUCTION_FILES[$i]}"

        log_info "指示書読み込み: $PANE_NAME → $INSTRUCTION_FILE"
        tmux send-keys -t "$PANE_ID" "export JEDI_SYSTEM_PATH='$(pwd)'" C-m
        sleep 1
        tmux send-keys -t "$PANE_ID" "/read $(pwd)/instructions/$INSTRUCTION_FILE" C-m
        sleep 2
        tmux send-keys -t "$PANE_ID" "" C-m  # 実行完了状態にする
        sleep 1
    done

    log_success "✅ 指示書ファイル読み込み完了"
    echo ""

    # ========================================
    # STEP 8: デモ実行開始
    # ========================================
    log_info "🎯 STEP 8: デモ実行開始..."

    # 各Jediペインに待機状態メッセージ
    log_info "各Jediペインに待機状態メッセージを送信..."
    PANE_IDS=($(tmux list-panes -t "jedi:agents" -F "#{pane_id}"))
    PANE_NAMES=("Obi-Wan" "Anakin" "Luke" "Ashoka")

    # for i in {0..3}; do
    #     PANE_ID="${PANE_IDS[$i]}"
    #     PANE_NAME="${PANE_NAMES[$i]}"

    #     tmux send-keys -t "$PANE_ID" "echo '=== $PANE_NAME 待機中 ==='" C-m
    #     tmux send-keys -t "$PANE_ID" "echo 'Master Yodaからの指示を待っています...'" C-m
    #     tmux send-keys -t "$PANE_ID" "echo ''" C-m
    #     sleep 0.5
    # done

    # Master Yoda に初期指示送信
    log_info "Master Yoda に初期指示を送信..."
    tmux send-keys -t master 'あなたはYodaです。指示書に従って' C-m

    log_success "✅ デモ実行開始完了"
    echo ""

    # ========================================
    # セッション表示（--showオプション時）
    # ========================================
    if [ "$SHOW_SESSIONS" = true ]; then
        show_sessions_auto
        echo ""
        echo "🔍 期待される動作:"
        echo "  Yoda → Obi-Wan → Padawans の通信チェーンが自動実行中"
        echo "  新しいターミナルで各セッションの進行状況を確認できます"
    else
        echo "📺 手動確認方法:"
        echo "  1. Masterセッション確認: tmux attach-session -t master"
        echo "  2. Jediセッション確認:   tmux attach-session -t jedi"
    fi

    echo ""
    echo "🎉 自動化セットアップ完了！"
    echo ""

    # ========================================
    # 自動クリーンアップ（--keep-tools未指定時）
    # ========================================
    if [ "$KEEP_TOOLS" = false ]; then
        echo ""
        log_info "🧹 自動クリーンアップは数秒後に実行されます..."
        sleep 3

        # コピーしたファイルを削除
        if [ -f "$(pwd)/agent-send.sh" ]; then
            rm -f "$(pwd)/agent-send.sh"
            log_success "✅ agent-send.sh を削除"
        fi

        if [ -d "$(pwd)/instructions" ]; then
            rm -rf "$(pwd)/instructions"
            log_success "✅ instructions/ ディレクトリを削除"
        fi

        log_success "✅ 自動クリーンアップ完了"
        echo "💡 次回 --keep-tools オプションを使用するとファイルを保持できます"
    else
        echo ""
        log_info "🛠️ ツールファイルを保持しています"
        echo "📁 保持されたファイル:"
        echo "  - agent-send.sh"
        echo "  - instructions/"
    fi
fi
