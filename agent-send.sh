#!/bin/bash

# 🌟 Jedi間フォース通信スクリプト

# tmuxのbase-indexとpane-base-indexを動的に取得
get_tmux_indices() {
    local session="$1"
    local window_index=$(tmux show-options -t "$session" -g base-index 2>/dev/null | awk '{print $2}')
    local pane_index=$(tmux show-options -t "$session" -g pane-base-index 2>/dev/null | awk '{print $2}')

    # デフォルト値
    window_index=${window_index:-0}
    pane_index=${pane_index:-0}

    echo "$window_index $pane_index"
}

# ジェダイ→tmuxターゲット マッピング
get_agent_target() {
    case "$1" in
        "Yoda") echo "master" ;;
        "Obi-Wan"|"Anakin"|"Luke"|"Ashoka")
            # jediセッションのindexを動的に取得
            if tmux has-session -t jedi 2>/dev/null; then
                local indices=($(get_tmux_indices jedi))
                local window_index=${indices[0]}
                local pane_index=${indices[1]}

                # window名で取得（base-indexに依存しない）
                local window_name="agents"

                # pane番号を計算
                case "$1" in
                    "Obi-Wan") echo "jedi:$window_name.$((pane_index))" ;;
                    "Anakin") echo "jedi:$window_name.$((pane_index + 1))" ;;
                    "Luke") echo "jedi:$window_name.$((pane_index + 2))" ;;
                    "Ashoka") echo "jedi:$window_name.$((pane_index + 3))" ;;
                esac
            else
                echo ""
            fi
            ;;
        *) echo "" ;;
    esac
}

show_usage() {
    cat << EOF
🌟 Jedi間フォース通信

使用方法:
  $0 [ジェダイ名] [メッセージ]
  $0 --list

利用可能ジェダイ:
  Yoda    - ジェダイマスター
  Obi-Wan - ジェダイナイト
  Anakin  - パダワン A
  Luke    - パダワン B
  Ashoka  - パダワン C

使用例:
  $0 Yoda "指示書に従って"
  $0 Obi-Wan "フォースの修行開始指示"
  $0 Anakin "修行完了しました"
EOF
}

# ジェダイ一覧表示
show_agents() {
    echo "📋 利用可能なジェダイ:"
    echo "=========================="

    # masterセッション確認
    if tmux has-session -t master 2>/dev/null; then
        echo "  Yoda      → master           (ジェダイマスター)"
    else
        echo "  Yoda      → [未起動]        (ジェダイマスター)"
    fi

    # jediセッション確認
    if tmux has-session -t jedi 2>/dev/null; then
        local obiwan_target=$(get_agent_target "Obi-Wan")
        local anakin_target=$(get_agent_target "Anakin")
        local luke_target=$(get_agent_target "Luke")
        local ashoka_target=$(get_agent_target "Ashoka")

        echo "  Obi-Wan   → ${obiwan_target:-[エラー]}  (ジェダイナイト)"
        echo "  Anakin    → ${anakin_target:-[エラー]}  (パダワン A)"
        echo "  Luke      → ${luke_target:-[エラー]}  (パダワン B)"
        echo "  Ashoka    → ${ashoka_target:-[エラー]}  (パダワン C)"
    else
        echo "  Obi-Wan   → [未起動]        (ジェダイナイト)"
        echo "  Anakin    → [未起動]        (パダワン A)"
        echo "  Luke      → [未起動]        (パダワン B)"
        echo "  Ashoka    → [未起動]        (パダワン C)"
    fi
}

# ログ記録
log_send() {
    local agent="$1"
    local message="$2"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')

    mkdir -p logs
    echo "[$timestamp] $agent: SENT - \"$message\"" >> logs/send_log.txt
}

# メッセージ送信
send_message() {
    local target="$1"
    local message="$2"

    echo "📤 送信中: $target ← '$message'"

    # Claude Codeのプロンプトを一度クリア
    tmux send-keys -t "$target" C-c
    sleep 0.3

    # メッセージ送信
    tmux send-keys -t "$target" "$message"
    sleep 0.1

    # エンター押下
    tmux send-keys -t "$target" C-m
    sleep 0.5
}

# ターゲット存在確認
check_target() {
    local target="$1"
    local session_name="${target%%:*}"

    if ! tmux has-session -t "$session_name" 2>/dev/null; then
        echo "❌ セッション '$session_name' が見つかりません"
        return 1
    fi

    return 0
}

# メイン処理
main() {
    if [[ $# -eq 0 ]]; then
        show_usage
        exit 1
    fi

    # --listオプション
    if [[ "$1" == "--list" ]]; then
        show_agents
        exit 0
    fi

    if [[ $# -lt 2 ]]; then
        show_usage
        exit 1
    fi

    local agent_name="$1"
    local message="$2"

    # ジェダイターゲット取得
    local target
    target=$(get_agent_target "$agent_name")

    if [[ -z "$target" ]]; then
        echo "❌ エラー: 不明なジェダイ '$agent_name'"
        echo "利用可能ジェダイ: $0 --list"
        exit 1
    fi

    # ターゲット確認
    if ! check_target "$target"; then
        exit 1
    fi

    # メッセージ送信
    send_message "$target" "$message"

    # ログ記録
    log_send "$agent_name" "$message"

    echo "✅ 送信完了: $agent_name に '$message'"

    return 0
}

main "$@"
