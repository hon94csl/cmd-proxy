#!/bin/bash

# 全局代理管理脚本
# 使用方法: proxy on/off/status

# 代理配置
PROXY_HOST="127.0.0.1"
PROXY_PORT="1087"
PROXY_URL="http://$PROXY_HOST:$PROXY_PORT"

# 配置文件路径
ZSHRC="$HOME/.zshrc"
BASHRC="$HOME/.bashrc"
BASHPROFILE="$HOME/.bash_profile"

# 检查当前代理状态
check_proxy() {
    if [ -n "$http_proxy" ] || [ -n "$HTTP_PROXY" ]; then
        echo "✅ 当前代理状态: 已启用"
        echo "   HTTP代理: $http_proxy"
        echo "   HTTPS代理: $https_proxy"
        echo "   Git代理: $(git config --global --get http.proxy 2>/dev/null || echo '未设置')"
    else
        echo "❌ 当前代理状态: 未启用"
    fi
}

# 启用代理
enable_proxy() {
    export http_proxy=$PROXY_URL
    export https_proxy=$PROXY_URL
    export HTTP_PROXY=$PROXY_URL
    export HTTPS_PROXY=$PROXY_URL
    export all_proxy=$PROXY_URL
    export ALL_PROXY=$PROXY_URL
    
    # 设置 git 代理
    git config --global http.proxy $PROXY_URL 2>/dev/null
    git config --global https.proxy $PROXY_URL 2>/dev/null
    
    # 设置 npm 代理（如果安装了 npm）
    if command -v npm &> /dev/null; then
        npm config set proxy $PROXY_URL 2>/dev/null
        npm config set https-proxy $PROXY_URL 2>/dev/null
    fi
    
    # 设置 yarn 代理（如果安装了 yarn）
    if command -v yarn &> /dev/null; then
        yarn config set proxy $PROXY_URL 2>/dev/null
        yarn config set https-proxy $PROXY_URL 2>/dev/null
    fi
    
    echo "🚀 代理已启用: $PROXY_URL"
    check_proxy
}

# 禁用代理
disable_proxy() {
    unset http_proxy
    unset https_proxy
    unset HTTP_PROXY
    unset HTTPS_PROXY
    unset all_proxy
    unset ALL_PROXY
    
    # 清除 git 代理
    git config --global --unset http.proxy 2>/dev/null
    git config --global --unset https.proxy 2>/dev/null
    
    # 清除 npm 代理
    if command -v npm &> /dev/null; then
        npm config delete proxy 2>/dev/null
        npm config delete https-proxy 2>/dev/null
    fi
    
    # 清除 yarn 代理
    if command -v yarn &> /dev/null; then
        yarn config delete proxy 2>/dev/null
        yarn config delete https-proxy 2>/dev/null
    fi
    
    echo "🛑 代理已禁用"
    check_proxy
}

# 测试代理连接
test_proxy() {
    echo "🧪 测试代理连接..."
    
    if [ -n "$http_proxy" ]; then
        # 使用代理测试连接
        if curl -s --proxy $http_proxy --connect-timeout 5 "http://www.google.com" > /dev/null 2>&1; then
            echo "✅ 代理连接测试成功"
        else
            echo "❌ 代理连接测试失败"
        fi
    else
        # 不使用代理测试连接
        if curl -s --connect-timeout 5 "http://www.baidu.com" > /dev/null 2>&1; then
            echo "✅ 直连测试成功"
        else
            echo "❌ 直连测试失败"
        fi
    fi
}

# 显示帮助信息
show_help() {
    echo "🌐 代理管理脚本 v1.0"
    echo ""
    echo "用法:"
    echo "  proxy on     启用代理"
    echo "  proxy off    禁用代理"
    echo "  proxy status 查看代理状态"
    echo "  proxy test   测试代理连接"
    echo "  proxy help   显示此帮助信息"
    echo ""
    echo "当前代理配置: $PROXY_URL"
    echo ""
    echo "支持的应用程序:"
    echo "  - HTTP/HTTPS 请求"
    echo "  - Git 操作"
    echo "  - NPM 包管理"
    echo "  - Yarn 包管理"
}

# 主逻辑
case "$1" in
    "on"|"enable"|"start")
        enable_proxy
        ;;
    "off"|"disable"|"stop")
        disable_proxy
        ;;
    "status"|"check"|"info")
        check_proxy
        ;;
    "test"|"ping")
        test_proxy
        ;;
    "help"|"-h"|"--help"|"")
        show_help
        ;;
    *)
        echo "❌ 未知命令: $1"
        echo "使用 'proxy help' 查看帮助信息"
        exit 1
        ;;
esac
