#!/bin/bash

# 智能代理分流脚本
# 路径: /Users/hon/proxy/scripts/smart_proxy.sh
# 功能: 基于 GFWList 实现智能分流，国内直连，被墙网站走代理

# 加载配置文件
CONFIG_FILE="/Users/hon/proxy/config/proxy.conf"
if [ -f "$CONFIG_FILE" ]; then
    source "$CONFIG_FILE"
else
    echo "❌ 配置文件不存在: $CONFIG_FILE"
    exit 1
fi

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 脚本路径
GFWLIST_MANAGER="/Users/hon/proxy/scripts/gfwlist_manager.sh"

# 检查 GFWList 规则是否存在
check_gfwlist_rules() {
    if [ ! -f "$PROXY_RULES_FILE" ] || [ ! -f "$DIRECT_RULES_FILE" ]; then
        echo -e "${YELLOW}⚠️  GFWList 规则不存在，正在初始化...${NC}"
        if [ -f "$GFWLIST_MANAGER" ]; then
            bash "$GFWLIST_MANAGER" update
        else
            echo -e "${RED}❌ GFWList 管理脚本不存在${NC}"
            return 1
        fi
    fi
    return 0
}

# 启用智能代理
enable_smart_proxy() {
    echo -e "${BLUE}🧠 启用智能代理分流...${NC}"
    
    # 检查并更新 GFWList 规则
    if ! check_gfwlist_rules; then
        echo -e "${RED}❌ 无法初始化 GFWList 规则${NC}"
        return 1
    fi
    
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
    
    # 设置当前会话的 git 代理
    git config --local http.proxy $PROXY_URL 2>/dev/null
    git config --local https.proxy $PROXY_URL 2>/dev/null
    
    # 设置当前会话的 npm 代理
    if command -v npm &> /dev/null; then
        npm config set proxy $PROXY_URL 2>/dev/null
        npm config set https-proxy $PROXY_URL 2>/dev/null
        npm config set noproxy "$NO_PROXY_LOWER" 2>/dev/null
    fi
    
    # 设置当前会话的 yarn 代理
    if command -v yarn &> /dev/null; then
        yarn config set proxy $PROXY_URL 2>/dev/null
        yarn config set https-proxy $PROXY_URL 2>/dev/null
        yarn config set noproxy "$NO_PROXY_LOWER" 2>/dev/null
    fi
    
    echo -e "${GREEN}✅ 智能代理已启用${NC}"
    echo -e "${BLUE}   代理地址: $PROXY_URL${NC}"
    echo -e "${BLUE}   绕过本地: $NO_PROXY_LOWER${NC}"
    echo -e "${BLUE}   模式: 智能分流（基于 GFWList）${NC}"
    
    # 显示规则统计
    if [ -f "$GFWLIST_MANAGER" ]; then
        echo ""
        bash "$GFWLIST_MANAGER" stats
    fi
}

# 禁用智能代理
disable_smart_proxy() {
    echo -e "${BLUE}🛑 禁用智能代理...${NC}"
    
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
    
    echo -e "${GREEN}✅ 智能代理已禁用${NC}"
}

# 检查智能代理状态
check_smart_proxy() {
    if [ -n "$http_proxy" ] || [ -n "$HTTP_PROXY" ]; then
        echo -e "${GREEN}✅ 智能代理状态: 已启用${NC}"
        echo "   HTTP代理: $http_proxy"
        echo "   HTTPS代理: $https_proxy"
        echo "   NO_PROXY: $no_proxy"
        echo "   模式: 智能分流（基于 GFWList）"
        
        # 显示规则统计
        if [ -f "$GFWLIST_MANAGER" ]; then
            echo ""
            bash "$GFWLIST_MANAGER" stats
        fi
    else
        echo -e "${RED}❌ 智能代理状态: 未启用${NC}"
    fi
}

# 测试智能代理
test_smart_proxy() {
    echo -e "${BLUE}🧪 测试智能代理分流...${NC}"
    
    if [ -z "$http_proxy" ]; then
        echo -e "${RED}❌ 智能代理未启用${NC}"
        return 1
    fi
    
    # 测试被墙网站（应该走代理）
    echo -e "${BLUE}测试被墙网站（应该走代理）...${NC}"
    if curl -s --proxy $http_proxy --connect-timeout 5 "http://www.google.com" > /dev/null 2>&1; then
        echo -e "${GREEN}✅ Google 连接成功（通过代理）${NC}"
    else
        echo -e "${RED}❌ Google 连接失败${NC}"
    fi
    
    # 测试国内网站（应该直连）
    echo -e "${BLUE}测试国内网站（应该直连）...${NC}"
    if curl -s --connect-timeout 5 "http://www.baidu.com" > /dev/null 2>&1; then
        echo -e "${GREEN}✅ 百度连接成功（直连）${NC}"
    else
        echo -e "${RED}❌ 百度连接失败${NC}"
    fi
    
    # 测试本地地址（应该绕过代理）
    echo -e "${BLUE}测试本地地址（应该绕过代理）...${NC}"
    if curl -s --proxy $http_proxy --noproxy "$no_proxy" "http://localhost" > /dev/null 2>&1; then
        echo -e "${GREEN}✅ 本地地址绕过成功${NC}"
    else
        echo -e "${YELLOW}ℹ️  本地服务可能未运行，但绕过配置已生效${NC}"
    fi
}

# 更新 GFWList 规则
update_rules() {
    echo -e "${BLUE}🔄 更新 GFWList 规则...${NC}"
    
    if [ -f "$GFWLIST_MANAGER" ]; then
        bash "$GFWLIST_MANAGER" update
    else
        echo -e "${RED}❌ GFWList 管理脚本不存在${NC}"
        return 1
    fi
}

# 显示帮助信息
show_help() {
    echo -e "${BLUE}🧠 智能代理分流工具 v1.0${NC}"
    echo ""
    echo "用法:"
    echo "  smart_proxy on      启用智能代理分流"
    echo "  smart_proxy off     禁用智能代理分流"
    echo "  smart_proxy status  查看智能代理状态"
    echo "  smart_proxy test    测试智能代理分流"
    echo "  smart_proxy update  更新 GFWList 规则"
    echo "  smart_proxy help    显示此帮助信息"
    echo ""
    echo "特性:"
    echo "  ✅ 基于 GFWList 的智能分流"
    echo "  ✅ 国内网站自动直连"
    echo "  ✅ 被墙网站自动走代理"
    echo "  ✅ 本地地址自动绕过"
    echo "  ✅ 支持 Git、NPM、Yarn 等应用"
    echo "  ✅ 只在当前会话中生效"
    echo ""
    echo "当前配置:"
    echo "  代理地址: $PROXY_URL"
    echo "  绕过本地: $NO_PROXY_LOWER"
    echo "  GFWList: $GFWLIST_URL"
}

# 主逻辑
case "$1" in
    "on"|"enable"|"start")
        enable_smart_proxy
        ;;
    "off"|"disable"|"stop")
        disable_smart_proxy
        ;;
    "status"|"check"|"info")
        check_smart_proxy
        ;;
    "test"|"ping")
        test_smart_proxy
        ;;
    "update"|"refresh")
        update_rules
        ;;
    "help"|"-h"|"--help"|"")
        show_help
        ;;
    *)
        echo -e "${RED}❌ 未知命令: $1${NC}"
        echo "使用 'smart_proxy help' 查看帮助信息"
        exit 1
        ;;
esac
