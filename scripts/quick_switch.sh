#!/bin/bash

# 快速代理切换脚本
# 路径: /Users/hon/proxy/scripts/quick_switch.sh

# 加载配置文件
CONFIG_FILE="/Users/hon/proxy/config/proxy.conf"
if [ -f "$CONFIG_FILE" ]; then
    source "$CONFIG_FILE"
else
    echo "❌ 配置文件不存在: $CONFIG_FILE"
    exit 1
fi

# 快速启用代理
quick_on() {
    echo "🚀 快速启用代理..."
    
    # 设置环境变量
    export http_proxy=$PROXY_URL
    export https_proxy=$PROXY_URL
    export HTTP_PROXY=$PROXY_URL
    export HTTPS_PROXY=$PROXY_URL
    export all_proxy=$PROXY_URL
    export ALL_PROXY=$PROXY_URL
    
    # 设置常用应用代理
    git config --global http.proxy $PROXY_URL 2>/dev/null
    git config --global https.proxy $PROXY_URL 2>/dev/null
    
    echo "✅ 代理已启用: $PROXY_URL"
}

# 快速禁用代理
quick_off() {
    echo "🛑 快速禁用代理..."
    
    # 清除环境变量
    unset http_proxy https_proxy HTTP_PROXY HTTPS_PROXY all_proxy ALL_PROXY
    
    # 清除应用代理
    git config --global --unset http.proxy 2>/dev/null
    git config --global --unset https.proxy 2>/dev/null
    
    echo "✅ 代理已禁用"
}

# 显示状态
show_status() {
    if [ -n "$http_proxy" ]; then
        echo "🌐 代理状态: 已启用 ($http_proxy)"
    else
        echo "🌐 代理状态: 未启用"
    fi
}

# 主逻辑
case "$1" in
    "on"|"enable")
        quick_on
        ;;
    "off"|"disable")
        quick_off
        ;;
    "status")
        show_status
        ;;
    *)
        echo "用法: $0 {on|off|status}"
        echo "  on     启用代理"
        echo "  off    禁用代理"
        echo "  status 显示状态"
        exit 1
        ;;
esac
