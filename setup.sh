#!/bin/bash

# 🌟 Jedi Communication Demo 環境構築
# 参考: setup_full_environment.sh

set -e  # エラー時に停止

# オプション処理
AUTO_START=false
SHOW_SESSIONS=false
DEMO_MODE=false

# ヘルプ表示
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
    echo "  --help, -h      このヘルプを表示"
    echo ""
    echo "例:"
    echo "  ./setup.sh                    # 基本のtmux環境のみ構築"
    echo "  ./setup.sh --auto-start       # tmux環境構築 + Claude起動 + デモ実行"
    echo "  ./setup.sh --auto-start --show # 上記 + セッション自動表示"
    echo "  ./setup.sh --demo             # 完全自動化（推奨）"
}

# オプション解析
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

# 色付きログ関数
log_info() {
    echo -e "\033[1;32m[INFO]\033[0m $1"
}

log_success() {
    echo -e "\033[1;34m[SUCCESS]\033[0m $1"
}

log_warning() {
    echo -e "\033[1;33m[WARNING]\033[0m $1"
}

# Claude Code認証状態チェック
check_claude_auth() {
    log_info "Claude Code認証状態を確認中..."
    
    # claude --versionで認証状態を確認
    if timeout 5 claude --version >/dev/null 2>&1; then
        log_success "Claude Code認証済みを確認"
        return 0
    else
        log_warning "Claude Code初回認証が必要です"
        return 1
    fi
}

# リアルタイム監視機能
monitor_progress() {
    log_info "📊 進行状況監視開始..."
    
    local monitor_duration=60  # 60秒間監視
    local start_time=$(date +%s)
    
    while true; do
        local current_time=$(date +%s)
        local elapsed=$((current_time - start_time))
        
        if [ $elapsed -gt $monitor_duration ]; then
            log_info "監視時間終了 ($monitor_duration秒)"
            break
        fi
        
        # 完了ファイルの確認
        local completed_count=0
        if [ -f "./tmp/padawan_anakin_done.txt" ]; then ((completed_count++)); fi
        if [ -f "./tmp/padawan_luke_done.txt" ]; then ((completed_count++)); fi
        if [ -f "./tmp/padawan_ashoka_done.txt" ]; then ((completed_count++)); fi
        
        # 進行状況表示
        printf "\r⏳ 進行監視: %d/3 Padawan完了 | 経過時間: %ds " $completed_count $elapsed
        
        # 全員完了チェック
        if [ $completed_count -eq 3 ]; then
            echo ""
            log_success "✅ 全Padawan完了を検出！"
            
            # 完了通知
            if command -v osascript >/dev/null 2>&1; then
                osascript -e 'display notification "全Jediの修行が完了しました！" with title "Claude Code - Jedi Demo"'
                osascript -e 'afplay /System/Library/Sounds/Glass.aiff'
            fi
            
            return 0
        fi
        
        sleep 2
    done
    
    echo ""
    log_warning "監視時間が終了しました。手動で確認してください。"
    return 1
}

# セッション自動表示機能
show_sessions_auto() {
    log_info "🖥️  セッション自動表示開始..."
    
    # 新しいターミナルでjediセッション表示
    if command -v osascript >/dev/null 2>&1; then
        # macOS用: Terminal.appで新しいタブを開く
        osascript -e 'tell application "Terminal"
            do script "tmux attach-session -t jedi"
            delay 1
            do script "tmux attach-session -t master"
        end tell' &
        
        log_success "✅ 新しいターミナルでセッション表示を開始"
    else
        # Linux用: 既存のtmuxで分割表示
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

echo "🌟 Jedi Communication Demo 環境構築"
echo "=========================================="
echo ""

# STEP 1: 既存セッションクリーンアップ
log_info "🧹 既存セッションクリーンアップ開始..."

tmux kill-session -t jedi 2>/dev/null && log_info "jediセッション削除完了" || log_info "jediセッションは存在しませんでした"
tmux kill-session -t master 2>/dev/null && log_info "masterセッション削除完了" || log_info "masterセッションは存在しませんでした"

# 完了ファイルクリア
mkdir -p ./tmp
rm -f ./tmp/padawan*_done.txt 2>/dev/null && log_info "既存の完了ファイルをクリア" || log_info "完了ファイルは存在しませんでした"

log_success "✅ クリーンアップ完了"
echo ""

# STEP 2: jediセッション作成（4ペイン：Obi-Wan + Anakin,Luke,Ashoka）
log_info "⚔️ jediセッション作成開始 (4ペイン)..."

# セッション作成
log_info "セッション作成中..."
tmux new-session -d -s jedi -n "agents"

# セッション作成の確認
if ! tmux has-session -t jedi 2>/dev/null; then
    echo "❌ エラー: jediセッションの作成に失敗しました"
    exit 1
fi

log_info "セッション作成成功"

# 2x2グリッド作成（ウィンドウ名使用でbase-index非依存）
log_info "グリッド作成中..."

# 水平分割（ウィンドウ名で指定）
log_info "水平分割実行中..."
tmux split-window -h -t "jedi:agents"

# 左上ペインを選択して垂直分割
log_info "左側垂直分割実行中..."
tmux select-pane -t "jedi:agents" -L  # 左のペインを選択
tmux split-window -v

# 右上ペインを選択して垂直分割
log_info "右側垂直分割実行中..."
tmux select-pane -t "jedi:agents" -R  # 右のペインを選択
tmux split-window -v

# ペインの配置確認
log_info "ペイン配置確認中..."
PANE_COUNT=$(tmux list-panes -t "jedi:agents" | wc -l)
log_info "作成されたペイン数: $PANE_COUNT"

if [ "$PANE_COUNT" -ne 4 ]; then
    echo "❌ エラー: 期待されるペイン数(4)と異なります: $PANE_COUNT"
    exit 1
fi

# ペインの物理的な配置を取得（top-leftから順番に）
log_info "ペイン番号取得中..."
# tmuxのペイン番号を位置に基づいて取得
PANE_IDS=($(tmux list-panes -t "jedi:agents" -F "#{pane_id}" | sort))

log_info "検出されたペイン: ${PANE_IDS[*]}"

# ペインタイトル設定とセットアップ
log_info "ペインタイトル設定中..."
PANE_TITLES=("Obi-Wan" "Anakin" "Luke" "Ashoka")

for i in {0..3}; do
    PANE_ID="${PANE_IDS[$i]}"
    TITLE="${PANE_TITLES[$i]}"
    
    log_info "設定中: ${TITLE} (${PANE_ID})"
    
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

# STEP 3: masterセッション作成（1ペイン）
log_info "🌟 masterセッション作成開始..."

tmux new-session -d -s master
tmux send-keys -t master "cd $(pwd)" C-m
tmux send-keys -t master "export PS1='(\[\033[1;35m\]YODA\[\033[0m\]) \[\033[1;32m\]\w\[\033[0m\]\$ '" C-m
tmux send-keys -t master "echo '=== MASTER YODA セッション ==='" C-m
tmux send-keys -t master "echo 'ジェダイマスター'" C-m
tmux send-keys -t master "echo '========================'" C-m

log_success "✅ masterセッション作成完了"
echo ""

# STEP 4: 環境確認・表示
log_info "🔍 環境確認中..."

echo ""
echo "📊 セットアップ結果:"
echo "==================="

# tmuxセッション確認
echo "📺 Tmux Sessions:"
tmux list-sessions
echo ""

# ペイン構成表示
echo "📋 ペイン構成:"
echo "  jediセッション（4ペイン）:"
tmux list-panes -t "jedi:agents" -F "    Pane #{pane_id}: #{pane_title}"
echo ""
echo "  masterセッション（1ペイン）:"
echo "    Pane: YODA (ジェダイマスター)"

echo ""
log_success "🎉 Demo環境セットアップ完了！"
echo ""

# AUTO_STARTが有効でない場合のみ手動ステップを表示
if [ "$AUTO_START" = false ]; then
    # 手動操作ガイドも認証状態に応じて表示
    echo "📋 次のステップ（手動操作）:"
    echo "  1. 🔗 セッションアタッチ:"
    echo "     tmux attach-session -t jedi      # ジェダイ評議会確認"
    echo "     tmux attach-session -t master    # マスター確認"
    echo ""
    
    if check_claude_auth >/dev/null 2>&1; then
        echo "  2. 🌟 Claude Code起動（認証済み - 高速）:"
        echo "     # 手順1: Master起動（即座に起動）"
        echo "     tmux send-keys -t master 'claude' C-m"
        echo "     # 手順2: jedi一括起動（認証不要）"
        echo "     tmux list-panes -t jedi:agents -F '#{pane_id}' | while read pane; do"
        echo "         tmux send-keys -t \"\$pane\" 'claude' C-m"
        echo "     done"
        echo ""
        echo "     ✅ 認証済みのため、すべて即座に起動します"
    else
        echo "  2. 🌟 Claude Code起動（初回認証必要）:"
        echo "     # 手順1: Master認証（ブラウザで認証が必要）"
        echo "     tmux send-keys -t master 'claude' C-m"
        echo "     # 手順2: 認証後、jedi一括起動"
        echo "     tmux list-panes -t jedi:agents -F '#{pane_id}' | while read pane; do"
        echo "         tmux send-keys -t \"\$pane\" 'claude' C-m"
        echo "     done"
        echo ""
        echo "     ⚠️  初回のみブラウザでOAuth認証が必要です"
    fi
    
    echo ""
    echo "  3. 🎯 デモ実行: MASTERに「あなたはYodaです。指示書に従って」と入力"
    echo ""
    echo "💡 自動化オプション:"
    echo "     ./setup.sh --auto-start   # 上記ステップを自動実行"
fi

echo ""
echo "📜 指示書確認:"
echo "     YODA: instructions/master.md"
echo "     Obi-Wan: instructions/knight.md"
echo "     Anakin,Luke,Ashoka: instructions/padawan.md"
echo "     システム構造: CLAUDE.md"

# AUTO_STARTオプションが有効な場合の自動化処理
if [ "$AUTO_START" = true ]; then
    echo ""
    log_info "🚀 自動化オプションが有効です。Claude Code起動とデモ実行を開始..."
    echo ""
    
    # STEP 5: Claude Code自動起動
    log_info "🤖 STEP 5: Claude Code自動起動開始..."
    
    # 認証状態チェック
    if check_claude_auth; then
        # 認証済み: 短縮待機
        WAIT_TIME=3
        log_info "認証済みです。短縮待機時間で開始します"
        echo ""
        echo "✅ Claude Code認証済み - 高速起動モード"
        echo "   起動処理を開始します（${WAIT_TIME}秒待機）..."
        echo ""
    else
        # 初回認証: 通常待機
        WAIT_TIME=30
        echo ""
        echo "⚠️  重要: 初回認証が必要です"
        echo "   Masterセッションで認証プロンプトが表示されます"
        echo "   認証を許可してください（${WAIT_TIME}秒待機します）..."
        echo ""
    fi
    
    # Master Yoda認証
    log_info "Master Yoda でClaude起動開始..."
    tmux send-keys -t master 'claude' C-m
    
    # 動的認証待機
    for i in $(seq $WAIT_TIME -1 1); do
        if [ $WAIT_TIME -eq 3 ]; then
            echo -ne "\r⏳ Claude起動中... $i 秒"
        else
            echo -ne "\r⏳ 認証待機中... $i 秒"
        fi
        sleep 1
    done
    echo -ne "\r✅ 待機完了             \n"
    
    # Jedi各ペインでClaude起動
    log_info "Jediセッション各ペインでClaude起動開始..."
    
    PANE_IDS=($(tmux list-panes -t "jedi:agents" -F "#{pane_id}"))
    PANE_NAMES=("Obi-Wan" "Anakin" "Luke" "Ashoka")
    
    for i in {0..3}; do
        PANE_ID="${PANE_IDS[$i]}"
        PANE_NAME="${PANE_NAMES[$i]}"
        
        log_info "Claude起動: $PANE_NAME ($PANE_ID)"
        tmux send-keys -t "$PANE_ID" 'claude' C-m
        sleep 2  # 各起動間隔
    done
    
    log_success "✅ Claude Code起動完了"
    echo ""
    
    # Claude起動待機
    log_info "Claude Code初期化待機中..."
    for i in {10..1}; do
        echo -ne "\r⏳ Claude初期化待機... $i 秒"
        sleep 1
    done
    echo -ne "\r✅ Claude初期化完了       \n"
    echo ""
    
    # STEP 6: デモ実行自動開始
    log_info "🎯 STEP 6: デモ実行自動開始..."
    
    log_info "Master Yoda に初期指示を送信..."
    tmux send-keys -t master 'あなたはYodaです。指示書に従って' C-m
    
    log_success "✅ デモ実行開始完了"
    echo ""
    
    if [ "$SHOW_SESSIONS" = true ]; then
        # セッション自動表示
        show_sessions_auto
        echo ""
        
        # 監視機能付きでデモ実行
        if [ "$DEMO_MODE" = true ]; then
            log_info "🎯 完全自動化デモモード - リアルタイム監視開始"
            echo "🔍 期待される動作:"
            echo "  Yoda → Obi-Wan → Padawans の通信チェーンが自動実行中"
            echo "  新しいターミナルで各セッションの進行状況を確認できます"
            echo ""
            
            # バックグラウンドで監視開始
            monitor_progress &
            MONITOR_PID=$!
            
            echo "🎉 完全自動化デモ起動完了！"
            echo "💡 Ctrl+C で監視を停止できます"
            
            # 監視プロセス待機
            wait $MONITOR_PID
        else
            echo "🔍 期待される動作:"
            echo "  Yoda → Obi-Wan → Padawans の通信チェーンが自動実行中"
            echo "  新しいターミナルで各セッションの進行状況を確認できます"
        fi
    else
        echo "📺 手動確認方法:"
        echo "  1. Masterセッション確認: tmux attach-session -t master"
        echo "  2. Jediセッション確認:   tmux attach-session -t jedi"
        echo ""
        echo "🔍 期待される動作:"
        echo "  Yoda → Obi-Wan → Padawans の通信チェーンが自動実行されます"
        echo "  各セッションで進行状況を確認してください"
    fi
    
    echo ""
    echo "🎉 自動化セットアップ完了！"
    echo ""
    
fi

