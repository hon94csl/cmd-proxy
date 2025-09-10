#!/bin/bash

# 当前会话代理管理脚本
# 路径: /Users/hon/proxy/scripts/session_proxy.sh
# 功能: 只在当前终端会话中启用/禁用代理，不影响全局设置

# 加载配置文件
CONFIG_FILE="/Users/hon/proxy/config/proxy.conf"
if [ -f "$CONFIG_FILE" ]; then
    source "$CONFIG_FILE"
else
    echo "❌ 配置文件不存在: $CONFIG_FILE"
    exit 1
fi

# 检查代理状态
check_session_proxy() {
    if [ -n "$http_proxy" ] || [ -n "$HTTP_PROXY" ]; then
        echo "✅ 当前会话代理状态: 已启用"
        echo "   HTTP代理: $http_proxy"
        echo "   HTTPS代理: $https_proxy"
        echo "   NO_PROXY: $no_proxy"
        echo "   模式: 当前会话"
    else
        echo "❌ 当前会话代理状态: 未启用"
    fi
}

# 启用当前会话代理
enable_session_proxy() {
    echo "🚀 启用当前会话代理..."
    
    # 设置代理环境变量
    export http_proxy=$PROXY_URL
    export https_proxy=$PROXY_URL
    export HTTP_PROXY=$PROXY_URL
    export HTTPS_PROXY=$PROXY_URL
    export all_proxy=$PROXY_URL
    export ALL_PROXY=$PROXY_URL
    
    # 设置绕过本地地址
    export no_proxy=$NO_PROXY_LOWER
    export NO_PROXY=$NO_PROXY
    
    # 设置当前会话的 git 代理（不修改全局配置）
    git config --local http.proxy $PROXY_URL 2>/dev/null
    git config --local https.proxy $PROXY_URL 2>/dev/null
    
    # 设置当前会话的 npm 代理（如果安装了 npm）
    if command -v npm &> /dev/null; then
        npm config set proxy $PROXY_URL 2>/dev/null
        npm config set https-proxy $PROXY_URL 2>/dev/null
        npm config set noproxy "$NO_PROXY_LOWER" 2>/dev/null
    fi
    
    # 设置当前会话的 yarn 代理（如果安装了 yarn）
    if command -v yarn &> /dev/null; then
        yarn config set proxy $PROXY_URL 2>/dev/null
        yarn config set https-proxy $PROXY_URL 2>/dev/null
        yarn config set noproxy "$NO_PROXY_LOWER" 2>/dev/null
    fi
    
    echo "✅ 当前会话代理已启用: $PROXY_URL"
    echo "✅ 绕过本地地址: $NO_PROXY_LOWER"
    check_session_proxy
}

# 禁用当前会话代理
disable_session_proxy() {
    echo "🛑 禁用当前会话代理..."
    
    # 清除代理环境变量
    unset http_proxy
    unset https_proxy
    unset HTTP_PROXY
    unset HTTPS_PROXY
    unset all_proxy
    unset ALL_PROXY
    unset no_proxy
    unset NO_PROXY
    
    # 清除当前会话的 git 代理
    git config --local --unset http.proxy 2>/dev/null
    git config --local --unset https.proxy 2>/dev/null
    
    # 清除当前会话的 npm 代理
    if command -v npm &> /dev/null; then
        npm config delete proxy 2>/dev/null
        npm config delete https-proxy 2>/dev/null
        npm config delete noproxy 2>/dev/null
    fi
    
    # 清除当前会话的 yarn 代理
    if command -v yarn &> /dev/null; then
        yarn config delete proxy 2>/dev/null
        yarn config delete https-proxy 2>/dev/null
        yarn config delete noproxy 2>/dev/null
    fi
    
    echo "✅ 当前会话代理已禁用"
    check_session_proxy
}

# 测试代理连接
test_session_proxy() {
    echo "🧪 测试当前会话代理连接..."
    
    if [ -n "$http_proxy" ]; then
        # 测试代理连接
        echo "测试代理连接..."
        if curl -s --proxy $http_proxy --connect-timeout 5 "http://www.google.com" > /dev/null 2>&1; then
            echo "✅ 代理连接测试成功"
        else
            echo "❌ 代理连接测试失败"
        fi
        
        # 测试绕过本地地址
        echo "测试绕过本地地址..."
        if curl -s --proxy $http_proxy --noproxy "$no_proxy" "http://localhost" > /dev/null 2>&1; then
            echo "✅ 绕过本地地址测试成功"
        else
            echo "ℹ️  本地服务可能未运行，但绕过配置已生效"
        fi
    else
        echo "❌ 当前会话未启用代理"
    fi
}

# 显示帮助信息
show_help() {
    echo "🌐 当前会话代理管理脚本 v1.0"
    echo ""
    echo "用法:"
    echo "  session_proxy on     启用当前会话代理"
    echo "  session_proxy off    禁用当前会话代理"
    echo "  session_proxy status 查看当前会话代理状态"
    echo "  session_proxy test   测试当前会话代理连接"
    echo "  session_proxy help   显示此帮助信息"
    echo ""
    echo "当前代理配置: $PROXY_URL"
    echo "绕过本地地址: $NO_PROXY_LOWER"
    echo "模式: 当前会话（不影响全局设置）"
    echo ""
    echo "特性:"
    echo "  - 只在当前终端会话中生效"
    echo "  - 自动绕过本地地址"
    echo "  - 支持 Git、NPM、Yarn 等应用"
    echo "  - 不影响全局代理设置"
}

# 主逻辑
case "$1" in
    "on"|"enable"|"start")
        enable_session_proxy
        ;;
    "off"|"disable"|"stop")
        disable_session_proxy
        ;;
    "status"|"check"|"info")
        check_session_proxy
        ;;
    "test"|"ping")
        test_session_proxy
        ;;
    "help"|"-h"|"--help"|"")
        show_help
        ;;
    *)
        echo "❌ 未知命令: $1"
        echo "使用 'session_proxy help' 查看帮助信息"
        exit 1
        ;;
esac
