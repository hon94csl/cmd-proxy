# 代理管理工具

一个简单易用的命令行代理管理工具，支持当前会话和全局代理模式，自动绕过本地地址。

## 功能特性

- ✅ **当前会话模式**：默认模式，只在当前终端会话中生效
- ✅ **智能分流模式**：基于 GFWList 的智能分流，国内直连，被墙网站走代理
- ✅ **全局模式**：可选的全局代理设置
- ✅ **自动绕过本地地址**：智能绕过 localhost、127.0.0.1 等本地地址
- ✅ **GFWList 支持**：自动下载和更新 GFWList 规则
- ✅ **多应用支持**：支持 Git、NPM、Yarn、Composer、Pip、Go 等
- ✅ **简洁命令**：使用 `p` 命令快速管理代理
- ✅ **连接测试**：内置代理连接测试功能

## 快速开始

### 1. 安装

```bash
# 进入项目目录
cd /Users/hon/proxy

# 运行安装脚本
./install.sh
```

### 2. 重新加载 shell 配置

```bash
# 对于 zsh
source ~/.zshrc

# 对于 bash
source ~/.bashrc
# 或
source ~/.bash_profile
```

### 3. 使用代理

```bash
# 启用当前会话代理（推荐）
p on

# 启用智能分流代理（基于 GFWList）
p smart on

# 禁用代理
p off
p smart off

# 查看代理状态
p status
p smart status

# 测试代理连接
p test
p smart test

# 更新 GFWList 规则
p smart update

# 查看帮助
p help
```

## 命令说明

### 当前会话模式（默认）

| 命令 | 说明 |
|------|------|
| `p on` | 启用当前会话代理 |
| `p off` | 禁用当前会话代理 |
| `p status` | 查看代理状态 |
| `p test` | 测试代理连接 |

### 智能分流模式（推荐）

| 命令 | 说明 |
|------|------|
| `p smart on` | 启用智能分流代理（基于 GFWList） |
| `p smart off` | 禁用智能分流代理 |
| `p smart status` | 查看智能分流状态 |
| `p smart test` | 测试智能分流连接 |
| `p smart update` | 更新 GFWList 规则 |

### 全局模式

| 命令 | 说明 |
|------|------|
| `p global on` | 启用全局代理 |
| `p global off` | 禁用全局代理 |
| `p global status` | 查看全局代理状态 |
| `p global test` | 测试全局代理连接 |

## 配置说明

### 代理配置 (`config/proxy.conf`)

```bash
# 代理服务器配置
PROXY_HOST="127.0.0.1"
PROXY_PORT="1087"
PROXY_URL="http://$PROXY_HOST:$PROXY_PORT"

# 代理类型
PROXY_TYPE="http"

# 绕过本地地址配置
NO_PROXY="localhost,127.0.0.1,::1,0.0.0.0,10.0.0.0/8,172.16.0.0/12,192.168.0.0/16,*.local"

# 代理模式
PROXY_MODE="session"  # session: 当前会话, global: 全局, gfwlist: 智能分流

# GFWList 配置
GFWLIST_ENABLED=true
GFWLIST_URL="https://raw.githubusercontent.com/gfwlist/gfwlist/master/gfwlist.txt"
GFWLIST_CACHE="/Users/hon/proxy/cache/gfwlist.txt"
GFWLIST_UPDATE_INTERVAL=86400  # 24小时更新一次

# 国内直连域名列表
CHINA_DOMAINS=("baidu.com" "qq.com" "taobao.com" "tmall.com" "jd.com" "sina.com.cn" "sohu.com" "163.com" "126.com" "weibo.com" "zhihu.com" "bilibili.com" "douban.com" "tieba.baidu.com" "csdn.net" "github.io" "gitee.com")
```

### 支持的应用程序

- **HTTP/HTTPS 请求**：curl、wget 等
- **Git**：git clone、git push 等操作
- **NPM**：npm install、npm publish 等
- **Yarn**：yarn install、yarn add 等
- **Composer**：composer install 等
- **Pip**：pip install 等
- **Go**：go get、go mod 等

## 文件结构

```
/Users/hon/proxy/
├── config/
│   └── proxy.conf          # 代理配置文件
├── scripts/
│   ├── session_proxy.sh    # 当前会话代理管理脚本
│   ├── smart_proxy.sh      # 智能分流代理脚本
│   ├── gfwlist_manager.sh  # GFWList 规则管理脚本
│   └── quick_switch.sh     # 快速切换脚本
├── cache/
│   ├── gfwlist.txt         # GFWList 规则缓存
│   ├── proxy_rules.txt     # 代理规则文件
│   └── direct_rules.txt    # 直连规则文件
├── logs/
│   └── proxy.log           # 日志文件
├── p                       # p 命令主脚本
├── proxy_manager.sh        # 全局代理管理脚本
└── install.sh              # 安装脚本
```

## 使用场景

### 场景 1：开发时使用智能分流

```bash
# 启用智能分流代理
p smart on

# 进行开发操作（国内网站直连，被墙网站走代理）
git clone https://github.com/user/repo.git  # 走代理
npm install some-package                    # 走代理
curl https://www.baidu.com                  # 直连
curl https://www.google.com                 # 走代理

# 完成后禁用代理
p smart off
```

### 场景 2：临时使用代理

```bash
# 启用代理进行开发
p on

# 进行需要代理的操作
git clone https://github.com/user/repo.git
npm install some-package

# 完成后禁用代理
p off
```

### 场景 3：测试代理连接

```bash
# 启用智能分流代理
p smart on

# 测试连接
p smart test

# 如果测试失败，检查代理服务器是否运行
```

### 场景 4：更新 GFWList 规则

```bash
# 手动更新 GFWList 规则
p smart update

# 查看规则统计
p smart status
```

### 场景 5：全局代理设置

```bash
# 启用全局代理（影响所有终端会话）
p global on

# 查看全局状态
p global status

# 禁用全局代理
p global off
```

## 绕过本地地址

工具会自动配置以下地址绕过代理：

- `localhost`
- `127.0.0.1`
- `::1`
- `0.0.0.0`
- `10.0.0.0/8`（私有网络）
- `172.16.0.0/12`（私有网络）
- `192.168.0.0/16`（私有网络）
- `*.local`（本地域名）

## 故障排除

### 1. 代理连接失败

```bash
# 检查代理服务器是否运行
curl -I http://127.0.0.1:1087

# 测试代理连接
p test
```

### 2. 别名未生效

```bash
# 重新加载 shell 配置
source ~/.zshrc  # 或 source ~/.bashrc

# 检查别名是否设置
alias | grep "p="
```

### 3. 权限问题

```bash
# 给脚本添加执行权限
chmod +x /Users/hon/proxy/p
chmod +x /Users/hon/proxy/scripts/session_proxy.sh
```

## 智能分流原理

### GFWList 规则
- 自动下载和解析 GFWList 规则
- 支持通配符和正则表达式匹配
- 24小时自动更新规则

### 分流逻辑
1. **直连规则**：国内域名、本地地址、白名单域名
2. **代理规则**：被墙网站、黑名单域名
3. **默认行为**：未匹配的域名默认直连

### 支持的规则格式
- `||example.com` - 匹配 example.com 及其子域名
- `|https://example.com` - 精确匹配 https://example.com
- `example.com` - 包含 example.com 的域名

## 更新日志

### v1.1 (2024-01-XX)
- ✅ 添加 GFWList 智能分流功能
- ✅ 实现基于规则的自动分流
- ✅ 支持国内域名直连
- ✅ 添加 GFWList 规则管理
- ✅ 完善智能分流测试功能

### v1.0 (2024-01-XX)
- ✅ 添加当前会话代理模式
- ✅ 实现自动绕过本地地址
- ✅ 创建 `p` 命令别名
- ✅ 支持多应用代理设置
- ✅ 添加连接测试功能
- ✅ 完善文档和安装脚本

## 许可证

MIT License

## 贡献

欢迎提交 Issue 和 Pull Request！
