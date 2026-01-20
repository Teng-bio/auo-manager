#!/bin/bash
# auo-manager 安装脚本
# 安装所有 auo 增强工具

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

INSTALL_DIR="$HOME/.local/bin"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/scripts"

echo -e "${BLUE}=== auo-manager 安装程序 ===${NC}\n"

# 检查依赖
echo -e "${CYAN}[1/5]${NC} 检查依赖..."

# 检查 Python
if ! command -v python3 &> /dev/null; then
    echo -e "${RED}✗ Python 3 未安装${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Python 3${NC}"

# 检查 aiohttp
if ! python3 -c "import aiohttp" 2>/dev/null; then
    echo -e "${YELLOW}⚠ aiohttp 未安装，正在安装...${NC}"
    pip3 install aiohttp -q
fi
echo -e "${GREEN}✓ aiohttp${NC}"

# 检查 auo
if ! command -v auo &> /dev/null; then
    echo -e "${YELLOW}⚠ auo 未安装${NC}"
    echo -e "${YELLOW}请先安装 auo: npm install -g auo${NC}"
    exit 1
fi
echo -e "${GREEN}✓ auo${NC}"

# 创建安装目录
echo -e "\n${CYAN}[2/5]${NC} 创建目录..."
mkdir -p "$INSTALL_DIR"
mkdir -p "$HOME/.auo"
echo -e "${GREEN}✓ 目录已创建${NC}"

# 安装脚本
echo -e "\n${CYAN}[3/5]${NC} 安装脚本..."

SCRIPTS=(
    "auo-proxy"
    "auo-proxy-start"
    "auo-proxy-stop"
    "auo-proxy-status"
    "auo-start"
    "auo-models"
    "auo-select-model"
    "auo-quick-test"
)

for script in "${SCRIPTS[@]}"; do
    if [ -f "$SCRIPT_DIR/$script" ]; then
        cp "$SCRIPT_DIR/$script" "$INSTALL_DIR/"
        chmod +x "$INSTALL_DIR/$script"
        echo -e "  ${GREEN}✓${NC} $script"
    else
        echo -e "  ${YELLOW}⚠${NC} $script (未找到)"
    fi
done

# 安装 auo-start-v2 作为默认 auo-start
if [ -f "$HOME/.local/bin/auo-start-v2" ]; then
    # 备份旧版本
    if [ -f "$INSTALL_DIR/auo-start" ]; then
        mv "$INSTALL_DIR/auo-start" "$INSTALL_DIR/auo-start.backup"
        echo -e "  ${CYAN}ℹ${NC} 旧版本已备份为 auo-start.backup"
    fi
    cp "$HOME/.local/bin/auo-start-v2" "$INSTALL_DIR/auo-start"
    chmod +x "$INSTALL_DIR/auo-start"
    echo -e "  ${GREEN}✓${NC} auo-start (v2)"
fi

# 检查 PATH
echo -e "\n${CYAN}[4/5]${NC} 检查 PATH..."
if [[ ":$PATH:" != *":$INSTALL_DIR:"* ]]; then
    echo -e "${YELLOW}⚠ $INSTALL_DIR 不在 PATH 中${NC}"
    echo -e "${YELLOW}请添加以下行到 ~/.bashrc 或 ~/.zshrc:${NC}"
    echo -e "${CYAN}export PATH=\"\$HOME/.local/bin:\$PATH\"${NC}"
else
    echo -e "${GREEN}✓ PATH 配置正确${NC}"
fi

# 创建配置文件（如果不存在）
echo -e "\n${CYAN}[5/5]${NC} 初始化配置..."
if [ ! -f "$HOME/.auo/config.json" ]; then
    echo -e "${YELLOW}⚠ 配置文件不存在${NC}"
    echo -e "${YELLOW}请运行 'auo --add' 添加 API 配置${NC}"
else
    echo -e "${GREEN}✓ 配置文件已存在${NC}"
fi

# 安装完成
echo -e "\n${GREEN}=== 安装完成 ===${NC}\n"

echo -e "${BLUE}可用命令:${NC}"
echo -e "  ${CYAN}auo-start${NC}          - 智能启动 (支持代理模式)"
echo -e "  ${CYAN}auo-start --no-proxy${NC} - 直连模式启动"
echo -e "  ${CYAN}auo-proxy-start${NC}    - 启动代理服务"
echo -e "  ${CYAN}auo-proxy-stop${NC}     - 停止代理服务"
echo -e "  ${CYAN}auo-proxy-status${NC}   - 查看代理状态"
echo -e "  ${CYAN}auo-models${NC}         - 查看可用模型"
echo -e "  ${CYAN}auo-select-model${NC}   - 选择模型"
echo -e "  ${CYAN}auo-quick-test${NC}     - 快速测试端点"

echo -e "\n${BLUE}快速开始:${NC}"
echo -e "  1. 配置 API: ${CYAN}auo --add${NC}"
echo -e "  2. 启动代理: ${CYAN}auo-start${NC}"
echo -e "  3. 查看状态: ${CYAN}auo-proxy-status${NC}"

echo -e "\n${BLUE}文档:${NC}"
echo -e "  代理说明: ${CYAN}$SCRIPT_DIR/auo-proxy.md${NC}"

echo ""
