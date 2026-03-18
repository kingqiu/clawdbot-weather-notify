#!/bin/bash
#
# Crontab 管理脚本
# 用于安全地添加、删除、列出定时任务
#

set -e

# 配置
CRON_HISTORY_FILE="/root/clawd/memory/cron-history.md"
BACKUP_DIR="/root/clawd/backups"
LOG_FILE="/root/clawd/logs/cron-manager.log"

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 日志函数
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

# 备份当前 crontab
backup_crontab() {
    local backup_file="$BACKUP_DIR/crontab-backup-$(date +%Y-%m-%d-%H%M%S).txt"
    crontab -l > "$backup_file" 2>/dev/null || true
    log "已备份 crontab 到: $backup_file"
    echo "$backup_file"
}

# 添加任务
add_task() {
    local task_id="$1"
    local cron_expr="$2"
    local command="$3"
    local description="$4"

    log "准备添加任务: $task_id"

    # 备份
    backup_file=$(backup_crontab)

    # 检查任务是否已存在
    if crontab -l 2>/dev/null | grep -q "$task_id"; then
        echo -e "${YELLOW}警告: 任务 $task_id 可能已存在${NC}"
        read -p "是否继续? (y/n) " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            log "取消添加任务: $task_id"
            return 1
        fi
    fi

    # 添加任务
    (crontab -l 2>/dev/null; echo "$cron_expr $command # $task_id") | crontab -

    log "✅ 成功添加任务: $task_id"
    log "   Cron 表达式: $cron_expr"
    log "   命令: $command"

    # 更新历史文件
    update_history_add "$task_id" "$cron_expr" "$command" "$description"

    echo -e "${GREEN}✅ 任务添加成功！${NC}"
    echo "任务 ID: $task_id"
    echo "执行时间: $cron_expr"
    echo "执行命令: $command"
}

# 删除任务
remove_task() {
    local task_id="$1"

    log "准备删除任务: $task_id"

    # 备份
    backup_file=$(backup_crontab)

    # 检查任务是否存在
    if ! crontab -l 2>/dev/null | grep -q "# $task_id"; then
        echo -e "${RED}错误: 找不到任务 $task_id${NC}"
        return 1
    fi

    # 删除任务
    crontab -l 2>/dev/null | grep -v "# $task_id" | crontab -

    log "✅ 成功删除任务: $task_id"

    # 更新历史文件
    update_history_remove "$task_id"

    echo -e "${GREEN}✅ 任务删除成功！${NC}"
    echo "任务 ID: $task_id"
}

# 列出所有任务
list_tasks() {
    echo -e "${GREEN}=== 当前 Cron 任务 ===${NC}"
    echo ""

    crontab -l 2>/dev/null | while read -r line; do
        # 跳过空行和注释
        if [[ -z "$line" ]] || [[ "$line" =~ ^#.*$ ]]; then
            continue
        fi

        # 检查是否是 Clawdbot 管理的任务
        if [[ "$line" =~ \#([a-zA-Z0-9_-]+)$ ]]; then
            task_id="${BASH_REMATCH[1]}"
            echo -e "${GREEN}[$task_id]${NC}"
            echo "  $line"
        else
            echo -e "${YELLOW}[系统任务]${NC}"
            echo "  $line"
        fi
        echo ""
    done
}

# 更新历史文件 - 添加任务
update_history_add() {
    local task_id="$1"
    local cron_expr="$2"
    local command="$3"
    local description="$4"
    local timestamp=$(date '+%Y-%m-%d %H:%M')

    # 添加到历史文件
    cat >> "$CRON_HISTORY_FILE" << EOF

### $timestamp - 添加任务: $task_id
- **操作**: 添加新的 cron 任务
- **任务 ID**: $task_id
- **Cron 表达式**: \`$cron_expr\`
- **执行命令**: \`$command\`
- **功能说明**: $description
- **状态**: ✅ 成功

EOF

    log "已更新历史文件: $CRON_HISTORY_FILE"
}

# 更新历史文件 - 删除任务
update_history_remove() {
    local task_id="$1"
    local timestamp=$(date '+%Y-%m-%d %H:%M')

    cat >> "$CRON_HISTORY_FILE" << EOF

### $timestamp - 删除任务: $task_id
- **操作**: 删除 cron 任务
- **任务 ID**: $task_id
- **状态**: ✅ 成功

EOF

    log "已更新历史文件: $CRON_HISTORY_FILE"
}

# 显示帮助
show_help() {
    cat << EOF
Crontab 管理脚本

用法:
    $0 <command> [arguments]

命令:
    add <task_id> <cron_expr> <command> <description>
        添加新的定时任务

        示例:
        $0 add daily-report "0 23 * * * "/root/clawd/scripts/daily-report.sh" "每日报告生成"

    remove <task_id>
        删除定时任务

        示例:
        $0 remove daily-report

    list
        列出所有定时任务

    backup
        备份当前 crontab

    help
        显示此帮助信息

Cron 表达式格式:
    * * * * *
    │ │ │ │ │
    │ │ │ │ └─── 星期几 (0-7, 0和7都代表周日)
    │ │ │ └───── 月份 (1-12)
    │ │ └─────── 日期 (1-31)
    │ └───────── 小时 (0-23)
    └─────────── 分钟 (0-59)

    示例:
        0 23 * * *      每天 23:00
        */5 * * * *     每 5 分钟
        0 9 * * 1-5     周一到周五早上 9:00
        0 0 1 * *       每月1号凌晨

EOF
}

# 主函数
main() {
    # 确保目录存在
    mkdir -p "$BACKUP_DIR"
    mkdir -p "$(dirname "$LOG_FILE")"

    case "$1" in
        add)
            if [ $# -lt 4 ]; then
                echo -e "${RED}错误: 参数不足${NC}"
                echo "用法: $0 add <task_id> <cron_expr> <command> <description>"
                exit 1
            fi
            add_task "$2" "$3" "$4" "$5"
            ;;
        remove)
            if [ $# -lt 2 ]; then
                echo -e "${RED}错误: 参数不足${NC}"
                echo "用法: $0 remove <task_id>"
                exit 1
            fi
            remove_task "$2"
            ;;
        list)
            list_tasks
            ;;
        backup)
            backup_file=$(backup_crontab)
            echo -e "${GREEN}✅ 备份完成: $backup_file${NC}"
            ;;
        help|--help|-h)
            show_help
            ;;
        *)
            echo -e "${RED}错误: 未知命令 '$1'${NC}"
            echo ""
            show_help
            exit 1
            ;;
    esac
}

main "$@"
