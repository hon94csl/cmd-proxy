#!/bin/bash

# GFWList 规则管理脚本
# 路径: /Users/hon/proxy/scripts/gfwlist_manager.sh
# 功能: 下载、解析和管理 GFWList 规则

# 加载配置文件
CONFIG_FILE="/Users/hon/proxy/config/proxy.conf"
if [ -f "$CONFIG_FILE" ]; then
    source "$CONFIG_FILE"
else
    echo "❌ 配置文件不存在: $CONFIG_FILE"
    exit 1
fi

# 创建缓存目录
mkdir -p "$(dirname "$GFWLIST_CACHE")"
mkdir -p "$(dirname "$PROXY_RULES_FILE")"
mkdir -p "$(dirname "$DIRECT_RULES_FILE")"

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 检查是否需要更新 GFWList
check_update_needed() {
    if [ ! -f "$GFWLIST_CACHE" ]; then
        return 0  # 需要更新
    fi
    
    local last_update=$(stat -f "%m" "$GFWLIST_CACHE" 2>/dev/null || echo "0")
    local current_time=$(date +%s)
    local time_diff=$((current_time - last_update))
    
    if [ $time_diff -gt $GFWLIST_UPDATE_INTERVAL ]; then
        return 0  # 需要更新
    else
        return 1  # 不需要更新
    fi
}

# 下载 GFWList
download_gfwlist() {
    echo -e "${BLUE}📥 正在下载 GFWList...${NC}"
    
    if curl -s --connect-timeout 10 --max-time 30 "$GFWLIST_URL" -o "$GFWLIST_CACHE.tmp"; then
        mv "$GFWLIST_CACHE.tmp" "$GFWLIST_CACHE"
        echo -e "${GREEN}✅ GFWList 下载成功${NC}"
        return 0
    else
        echo -e "${RED}❌ GFWList 下载失败${NC}"
        rm -f "$GFWLIST_CACHE.tmp"
        return 1
    fi
}

# 解析 GFWList 规则
parse_gfwlist() {
    echo -e "${BLUE}🔍 正在解析 GFWList 规则...${NC}"
    
    if [ ! -f "$GFWLIST_CACHE" ]; then
        echo -e "${RED}❌ GFWList 缓存文件不存在${NC}"
        return 1
    fi
    
    # 解码 base64 内容
    local decoded_content=$(base64 -d "$GFWLIST_CACHE" 2>/dev/null)
    if [ $? -ne 0 ]; then
        echo -e "${RED}❌ GFWList 解码失败${NC}"
        return 1
    fi
    
    # 清空规则文件
    > "$PROXY_RULES_FILE"
    > "$DIRECT_RULES_FILE"
    
    # 解析规则
    echo "$decoded_content" | while IFS= read -r line; do
        # 跳过注释和空行
        if [[ "$line" =~ ^[[:space:]]*$ ]] || [[ "$line" =~ ^[[:space:]]*! ]]; then
            continue
        fi
        
        # 跳过特殊规则
        if [[ "$line" =~ ^[[:space:]]*\[ ]]; then
            continue
        fi
        
        # 处理代理规则
        if [[ "$line" =~ ^[[:space:]]*@ ]]; then
            # 白名单规则（直连）
            local rule=$(echo "$line" | sed 's/^[[:space:]]*@//')
            if [ -n "$rule" ]; then
                echo "$rule" >> "$DIRECT_RULES_FILE"
            fi
        else
            # 黑名单规则（代理）
            local rule=$(echo "$line" | sed 's/^[[:space:]]*//')
            if [ -n "$rule" ]; then
                echo "$rule" >> "$PROXY_RULES_FILE"
            fi
        fi
    done
    
    # 添加国内域名到直连规则
    for domain in "${CHINA_DOMAINS[@]}"; do
        echo "||$domain" >> "$DIRECT_RULES_FILE"
        echo "||*.$domain" >> "$DIRECT_RULES_FILE"
    done
    
    echo -e "${GREEN}✅ GFWList 规则解析完成${NC}"
    echo -e "${BLUE}   代理规则: $(wc -l < "$PROXY_RULES_FILE") 条${NC}"
    echo -e "${BLUE}   直连规则: $(wc -l < "$DIRECT_RULES_FILE") 条${NC}"
}

# 检查域名是否匹配规则
check_domain_match() {
    local domain="$1"
    local rules_file="$2"
    
    if [ ! -f "$rules_file" ]; then
        return 1
    fi
    
    while IFS= read -r rule; do
        # 跳过空行和注释
        if [[ -z "$rule" ]] || [[ "$rule" =~ ^[[:space:]]*! ]]; then
            continue
        fi
        
        # 处理通配符规则
        if [[ "$rule" =~ \|\| ]]; then
            local pattern=$(echo "$rule" | sed 's/^||//')
            if [[ "$domain" =~ $pattern ]] || [[ "$domain" =~ *.$pattern ]]; then
                return 0
            fi
        elif [[ "$rule" =~ \| ]]; then
            local pattern=$(echo "$rule" | sed 's/^|//')
            if [[ "$domain" == "$pattern" ]]; then
                return 0
            fi
        else
            if [[ "$domain" =~ $rule ]]; then
                return 0
            fi
        fi
    done < "$rules_file"
    
    return 1
}

# 判断域名是否需要代理
should_proxy() {
    local domain="$1"
    
    # 检查是否在直连规则中
    if check_domain_match "$domain" "$DIRECT_RULES_FILE"; then
        return 1  # 不需要代理
    fi
    
    # 检查是否在代理规则中
    if check_domain_match "$domain" "$PROXY_RULES_FILE"; then
        return 0  # 需要代理
    fi
    
    # 默认直连
    return 1
}

# 更新 GFWList
update_gfwlist() {
    echo -e "${BLUE}🔄 更新 GFWList 规则...${NC}"
    
    if download_gfwlist && parse_gfwlist; then
        echo -e "${GREEN}✅ GFWList 更新完成${NC}"
        return 0
    else
        echo -e "${RED}❌ GFWList 更新失败${NC}"
        return 1
    fi
}

# 显示规则统计
show_stats() {
    echo -e "${BLUE}📊 GFWList 规则统计${NC}"
    echo ""
    
    if [ -f "$PROXY_RULES_FILE" ]; then
        local proxy_count=$(wc -l < "$PROXY_RULES_FILE")
        echo -e "${RED}代理规则: $proxy_count 条${NC}"
    else
        echo -e "${RED}代理规则: 未生成${NC}"
    fi
    
    if [ -f "$DIRECT_RULES_FILE" ]; then
        local direct_count=$(wc -l < "$DIRECT_RULES_FILE")
        echo -e "${GREEN}直连规则: $direct_count 条${NC}"
    else
        echo -e "${GREEN}直连规则: 未生成${NC}"
    fi
    
    if [ -f "$GFWLIST_CACHE" ]; then
        local cache_size=$(du -h "$GFWLIST_CACHE" | cut -f1)
        local cache_time=$(stat -f "%Sm" "$GFWLIST_CACHE" 2>/dev/null || echo "未知")
        echo -e "${BLUE}缓存大小: $cache_size${NC}"
        echo -e "${BLUE}更新时间: $cache_time${NC}"
    else
        echo -e "${YELLOW}缓存文件: 不存在${NC}"
    fi
}

# 测试域名
test_domain() {
    local domain="$1"
    
    if [ -z "$domain" ]; then
        echo -e "${YELLOW}用法: $0 test <域名>${NC}"
        echo -e "${YELLOW}示例: $0 test google.com${NC}"
        return 1
    fi
    
    echo -e "${BLUE}🧪 测试域名: $domain${NC}"
    
    if should_proxy "$domain"; then
        echo -e "${RED}✅ 需要代理${NC}"
    else
        echo -e "${GREEN}✅ 直连${NC}"
    fi
}

# 显示帮助信息
show_help() {
    echo -e "${BLUE}🌐 GFWList 规则管理工具 v1.0${NC}"
    echo ""
    echo "用法:"
    echo "  gfwlist_manager update    更新 GFWList 规则"
    echo "  gfwlist_manager stats     显示规则统计"
    echo "  gfwlist_manager test      测试域名规则"
    echo "  gfwlist_manager help      显示此帮助信息"
    echo ""
    echo "示例:"
    echo "  gfwlist_manager update"
    echo "  gfwlist_manager test google.com"
    echo "  gfwlist_manager test baidu.com"
}

# 主逻辑
case "$1" in
    "update"|"refresh")
        update_gfwlist
        ;;
    "stats"|"status"|"info")
        show_stats
        ;;
    "test")
        test_domain "$2"
        ;;
    "help"|"-h"|"--help"|"")
        show_help
        ;;
    *)
        echo -e "${RED}❌ 未知命令: $1${NC}"
        echo "使用 'gfwlist_manager help' 查看帮助信息"
        exit 1
        ;;
esac
