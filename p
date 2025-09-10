#!/bin/bash

# p 命令 - 代理管理快捷命令
# 路径: /Users/hon/proxy/p
# 功能: 提供简洁的代理管理命令

# 加载配置文件
CONFIG_FILE="/Users/hon/proxy/config/proxy.conf"
if [ -f "$CONFIG_FILE" ]; then
    source "$CONFIG_FILE"
else
    echo "❌ 配置文件不存在: $CONFIG_FILE"
    exit 1
fi

# 脚本路径
SESSION_SCRIPT="/Users/hon/proxy/scripts/session_proxy.sh"
GLOBAL_SCRIPT="/Users/hon/proxy/proxy_manager.sh"
SMART_SCRIPT="/Users/hon/proxy/scripts/smart_proxy.sh"

# 检查脚本是否存在
if [ ! -f "$SESSION_SCRIPT" ]; then
    echo "❌ 会话代理脚本不存在: $SESSION_SCRIPT"
    exit 1
fi

if [ ! -f "$GLOBAL_SCRIPT" ]; then
    echo "❌ 全局代理脚本不存在: $GLOBAL_SCRIPT"
    exit 1
fi

if [ ! -f "$SMART_SCRIPT" ]; then
    echo "❌ 智能代理脚本不存在: $SMART_SCRIPT"
    exit 1
fi

# 显示帮助信息
show_help() {
    echo "🌐 p 命令 - 代理管理工具 v1.0"
    echo ""
    echo "用法:"
    echo "  p on         启用当前会话代理（推荐）"
    echo "  p off        禁用当前会话代理"
    echo "  p status     查看代理状态"
    echo "  p test       测试代理连接"
    echo "  p smart on   启用智能分流代理（基于 GFWList）"
    echo "  p smart off  禁用智能分流代理"
    echo "  p global on  启用全局代理"
    echo "  p global off 禁用全局代理"
    echo "  p help       显示此帮助信息"
    echo ""
    echo "当前配置:"
    echo "  代理地址: $PROXY_URL"
    echo "  绕过本地: $NO_PROXY_LOWER"
    echo "  默认模式: 当前会话"
    echo ""
    echo "说明:"
    echo "  - 默认使用当前会话模式，只在当前终端生效"
    echo "  - 使用 'smart' 参数启用智能分流（基于 GFWList）"
    echo "  - 使用 'global' 参数可切换到全局模式"
    echo "  - 当前会话模式会自动绕过本地地址"
    echo "  - 智能分流模式：国内直连，被墙网站走代理"
}

# 主逻辑
case "$1" in
    "on"|"enable"|"start")
        # 默认使用当前会话模式
        bash "$SESSION_SCRIPT" on
        ;;
    "off"|"disable"|"stop")
        # 默认使用当前会话模式
        bash "$SESSION_SCRIPT" off
        ;;
    "status"|"check"|"info")
        # 默认使用当前会话模式
        bash "$SESSION_SCRIPT" status
        ;;
    "test"|"ping")
        # 默认使用当前会话模式
        bash "$SESSION_SCRIPT" test
        ;;
    "smart")
        # 智能分流模式
        case "$2" in
            "on"|"enable"|"start")
                bash "$SMART_SCRIPT" on
                ;;
            "off"|"disable"|"stop")
                bash "$SMART_SCRIPT" off
                ;;
            "status"|"check"|"info")
                bash "$SMART_SCRIPT" status
                ;;
            "test"|"ping")
                bash "$SMART_SCRIPT" test
                ;;
            "update"|"refresh")
                bash "$SMART_SCRIPT" update
                ;;
            *)
                echo "❌ 智能模式未知命令: $2"
                echo "用法: p smart {on|off|status|test|update}"
                exit 1
                ;;
        esac
        ;;
    "global")
        # 全局模式
        case "$2" in
            "on"|"enable"|"start")
                bash "$GLOBAL_SCRIPT" on
                ;;
            "off"|"disable"|"stop")
                bash "$GLOBAL_SCRIPT" off
                ;;
            "status"|"check"|"info")
                bash "$GLOBAL_SCRIPT" status
                ;;
            "test"|"ping")
                bash "$GLOBAL_SCRIPT" test
                ;;
            *)
                echo "❌ 全局模式未知命令: $2"
                echo "用法: p global {on|off|status|test}"
                exit 1
                ;;
        esac
        ;;
    "help"|"-h"|"--help"|"")
        show_help
        ;;
    *)
        echo "❌ 未知命令: $1"
        echo "使用 'p help' 查看帮助信息"
        exit 1
        ;;
esac
