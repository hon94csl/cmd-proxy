#!/bin/bash

# 代理管理工具安装脚本
# 路径: /Users/hon/proxy/install.sh

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 项目路径
PROJECT_DIR="/Users/hon/proxy"
P_COMMAND="$PROJECT_DIR/p"

echo -e "${BLUE}🌐 代理管理工具安装脚本 v1.0${NC}"
echo ""

# 检查项目目录是否存在
if [ ! -d "$PROJECT_DIR" ]; then
    echo -e "${RED}❌ 项目目录不存在: $PROJECT_DIR${NC}"
    exit 1
fi

# 检查 p 命令是否存在
if [ ! -f "$P_COMMAND" ]; then
    echo -e "${RED}❌ p 命令文件不存在: $P_COMMAND${NC}"
    exit 1
fi

# 检测用户使用的 shell
if [ -n "$ZSH_VERSION" ]; then
    SHELL_RC="$HOME/.zshrc"
    SHELL_NAME="zsh"
elif [ -n "$BASH_VERSION" ]; then
    SHELL_RC="$HOME/.bashrc"
    SHELL_NAME="bash"
    if [ ! -f "$SHELL_RC" ]; then
        SHELL_RC="$HOME/.bash_profile"
    fi
else
    echo -e "${YELLOW}⚠️  无法检测到支持的 shell，请手动添加别名${NC}"
    echo "请将以下内容添加到您的 shell 配置文件中："
    echo "alias p='$P_COMMAND'"
    exit 0
fi

echo -e "${BLUE}检测到 shell: $SHELL_NAME${NC}"
echo -e "${BLUE}配置文件: $SHELL_RC${NC}"

# 检查别名是否已存在
if grep -q "alias p=" "$SHELL_RC" 2>/dev/null; then
    echo -e "${YELLOW}⚠️  别名 'p' 已存在于 $SHELL_RC${NC}"
    read -p "是否要更新现有别名? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo -e "${YELLOW}安装已取消${NC}"
        exit 0
    fi
    
    # 删除现有别名
    sed -i.bak '/alias p=/d' "$SHELL_RC"
    echo -e "${GREEN}✅ 已删除现有别名${NC}"
fi

# 添加别名
echo "alias p='$P_COMMAND'" >> "$SHELL_RC"
echo -e "${GREEN}✅ 已添加别名到 $SHELL_RC${NC}"

# 创建备份
if [ -f "$SHELL_RC.bak" ]; then
    rm "$SHELL_RC.bak"
fi

echo ""
echo -e "${GREEN}🎉 安装完成！${NC}"
echo ""
echo -e "${BLUE}使用方法:${NC}"
echo "  重新加载 shell 配置: source $SHELL_RC"
echo "  或者重新打开终端"
echo ""
echo -e "${BLUE}命令说明:${NC}"
echo "  p on         启用当前会话代理（推荐）"
echo "  p off        禁用当前会话代理"
echo "  p status     查看代理状态"
echo "  p test       测试代理连接"
echo "  p global on  启用全局代理"
echo "  p global off 禁用全局代理"
echo "  p help       显示帮助信息"
echo ""
echo -e "${BLUE}特性:${NC}"
echo "  ✅ 当前会话模式（默认）- 只在当前终端生效"
echo "  ✅ 自动绕过本地地址"
echo "  ✅ 支持 Git、NPM、Yarn 等应用"
echo "  ✅ 不影响全局代理设置"
echo ""
echo -e "${YELLOW}注意: 请确保代理服务器 $PROXY_HOST:$PROXY_PORT 正在运行${NC}"
