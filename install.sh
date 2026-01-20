#!/bin/bash
# auo-manager 安装脚本
# 将所有工具脚本安装到 ~/.local/bin

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}=== auo-manager 安装脚本 ===${NC}\n"

# 获取脚本所在目录
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
INSTALL_DIR="$HOME/.local/bin"

echo "项目目录: $SCRIPT_DIR"
echo "安装目录: $INSTALL_DIR"
echo ""

# 检查 auo 是否安装
if ! command -v auo &> /dev/null; then
    echo -e "${YELLOW}警告: auo 未安装${NC}"
    echo "请先安装 auo："
    echo "  pnpm i -g auo"
    echo ""
    read -p "是否继续安装工具脚本？(y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

# 创建安装目录
if [ ! -d "$INSTALL_DIR" ]; then
    echo "创建安装目录: $INSTALL_DIR"
    mkdir -p "$INSTALL_DIR"
fi

# 安装所有脚本
echo -e "${BLUE}正在安装脚本...${NC}"
SCRIPTS=(
    "auo-auto-switch"
    "auo-quick-test"
    "auo-models"
    "auo-select-model"
    "auo-start"
    "auo-monitor"
    "auo-daemon-start"
    "auo-daemon-stop"
    "auo-daemon-status"
)

for script in "${SCRIPTS[@]}"; do
    SOURCE="$SCRIPT_DIR/scripts/$script"
    TARGET="$INSTALL_DIR/$script"

    if [ -f "$SOURCE" ]; then
        cp "$SOURCE" "$TARGET"
        chmod +x "$TARGET"
        echo -e "  ${GREEN}✓${NC} $script"
    else
        echo -e "  ${RED}✗${NC} $script (文件不存在)"
    fi
done

echo ""

# 检查 PATH
if [[ ":$PATH:" != *":$INSTALL_DIR:"* ]]; then
    echo -e "${YELLOW}注意: $INSTALL_DIR 不在 PATH 中${NC}"
    echo "请将以下内容添加到 ~/.bashrc："
    echo "  export PATH=\"\$HOME/.local/bin:\$PATH\""
    echo ""
    echo "然后运行: source ~/.bashrc"
    echo ""
fi

# 检查配置文件
if [ ! -f "$HOME/.auo/config.json" ]; then
    echo -e "${YELLOW}注意: auo 配置文件不存在${NC}"
    echo "配置文件位置: ~/.auo/config.json"
    echo "参考配置示例: $SCRIPT_DIR/config/config.example.json"
    echo ""
    echo "请运行以下命令添加配置："
    echo "  auo --add"
    echo ""
fi

echo -e "${GREEN}=== 安装完成 ===${NC}\n"

echo "已安装的工具："
for script in "${SCRIPTS[@]}"; do
    echo "  - $script"
done

echo ""
echo "使用方法："
echo "  auo-start            # 智能启动 (自动检测和选择模型)"
echo "  auo-auto-switch      # 自动测试和切换"
echo "  auo-quick-test       # 快速 API 测试"
echo "  auo-models           # 查看可用模型"
echo "  auo-select-model     # 选择模型"
echo "  auo-monitor          # 定时监控"
echo "  auo-daemon-start     # 启动守护进程"
echo "  auo-daemon-stop      # 停止守护进程"
echo "  auo-daemon-status    # 查看守护进程状态"
echo ""
echo "查看文档: $SCRIPT_DIR/docs/"
echo ""

# 验证安装
echo -e "${BLUE}验证安装...${NC}"
FAILED=0
for script in "${SCRIPTS[@]}"; do
    if command -v "$script" &> /dev/null; then
        echo -e "  ${GREEN}✓${NC} $script 可用"
    else
        echo -e "  ${YELLOW}!${NC} $script 不在 PATH 中"
        FAILED=1
    fi
done

echo ""

if [ $FAILED -eq 1 ]; then
    echo -e "${YELLOW}某些工具不在 PATH 中，请运行:${NC}"
    echo "  source ~/.bashrc"
    echo ""
    echo "或新开一个终端窗口"
else
    echo -e "${GREEN}所有工具安装成功！${NC}"
fi

echo ""
echo -e "${BLUE}下一步:${NC}"
echo "  1. 确保 PATH 设置正确: echo \$PATH"
echo "  2. 运行自动切换: auo-auto-switch"
echo "  3. 智能启动 Claude Code: auo-start"
echo ""
