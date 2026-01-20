# auo Manager

**auo 自动切换和监控工具集**

一套用于管理 Claude Code 多配置的自动化工具，支持自动检测、智能切换和后台监控。

---

## 📋 项目简介

这是一个基于 [auo](https://github.com/millylee/auo) 的增强工具集，提供以下功能：

- 🔄 **自动测试和切换** - 自动找到可用的 API 端点
- ⚡ **快速网络测试** - 快速检查端点网络连通性
- 🔍 **定时监控** - 定时检测当前配置可用性
- 🛡️ **守护进程** - 持续监控和自动恢复
- 📚 **完整文档** - 详细的使用说明和故障排查

---

## 🚀 快速开始

### 前置要求

- Node.js >= 18.0.0
- pnpm >= 9.0.0
- auo 已安装（`pnpm i -g auo`）

### 安装

```bash
# 克隆或下载项目
cd /home/teng/claude_code/auo-manager

# 运行安装脚本
./install.sh
```

### 基本使用

```bash
# 自动测试并切换到可用配置
auo-auto-switch

# 快速网络测试
auo-quick-test

# 启动 Claude Code
auo
```

---

## 📁 项目结构

```
auo-manager/
├── README.md                   # 项目说明
├── install.sh                  # 安装脚本
├── .gitignore                  # Git 忽略配置
├── scripts/                    # 工具脚本
│   ├── auo-auto-switch        # 自动测试和切换
│   ├── auo-quick-test         # 快速网络测试
│   ├── auo-monitor            # 定时监控脚本
│   ├── auo-daemon-start       # 启动守护进程
│   ├── auo-daemon-stop        # 停止守护进程
│   └── auo-daemon-status      # 查看守护进程状态
├── docs/                       # 文档目录
│   ├── 快速参考卡.md          # 日常速查
│   ├── 完整使用手册.md        # 详细说明
│   ├── 自动测试工具说明.md    # 自动测试详解
│   ├── 后台监控完全指南.md    # 后台运行方案
│   ├── 检测逻辑和后台运行说明.md
│   └── 配置总结.md            # 配置总览
└── config/                     # 配置目录
    └── config.example.json    # 配置示例
```

---

## 🔧 工具说明

### 核心工具

#### auo-auto-switch
自动测试所有配置，找到第一个可用的端点并切换。

```bash
auo-auto-switch
```

**功能：**
- 依次测试所有配置
- 实际调用 API 验证功能
- 自动切换到可用配置

#### auo-quick-test
快速测试端点网络连通性。

```bash
auo-quick-test
```

**功能：**
- 只测试网络（不调用 API）
- 速度更快（3秒/配置）
- 不消耗 API 配额

### 监控工具

#### auo-monitor
定时监控脚本，用于 cron 定时任务。

```bash
# 手动运行
auo-monitor

# 或设置 cron（每小时检测）
crontab -e
# 添加：0 * * * * /home/teng/.local/bin/auo-monitor
```

#### auo-daemon-*
守护进程管理工具，持续监控配置。

```bash
# 启动守护进程
auo-daemon-start

# 查看状态
auo-daemon-status

# 停止守护进程
auo-daemon-stop
```

---

## 📖 使用场景

### 场景 1：每天开始工作
```bash
auo-auto-switch    # 找到可用配置
auo                # 启动 Claude Code
```

### 场景 2：端点突然不可用
```bash
# Ctrl+C 退出当前会话
auo-auto-switch    # 自动切换
auo                # 继续使用
/resume            # 恢复对话
```

### 场景 3：长时间工作（自动化）
```bash
# 设置定时任务（每小时检测）
crontab -e
# 添加：0 * * * * /home/teng/.local/bin/auo-monitor

# 查看日志
tail -f ~/.auo/monitor.log
```

### 场景 4：24小时运行（守护进程）
```bash
# 启动守护进程
nohup auo-daemon-start &

# 查看状态
auo-daemon-status
```

---

## 🔄 后台监控方案

### 方案 1：手动运行（推荐）
适合端点稳定的情况，遇到问题时手动切换。

```bash
auo-auto-switch
auo
```

### 方案 2：定时任务（推荐长时间工作）
自动定时检测，适合长时间工作场景。

```bash
crontab -e
# 添加：0 * * * * /home/teng/.local/bin/auo-monitor
```

### 方案 3：守护进程（高可用）
持续监控，适合端点不稳定的情况。

```bash
nohup auo-daemon-start &
```

**详细说明：** 查看 `docs/后台监控完全指南.md`

---

## 📚 文档索引

1. **[快速参考卡](docs/快速参考卡.md)** - 日常速查
2. **[完整使用手册](docs/完整使用手册.md)** - 详细说明
3. **[自动测试工具说明](docs/自动测试工具说明.md)** - 自动测试详解
4. **[后台监控完全指南](docs/后台监控完全指南.md)** - 后台运行方案
5. **[检测逻辑和后台运行说明](docs/检测逻辑和后台运行说明.md)** - 核心逻辑说明
6. **[配置总结](docs/配置总结.md)** - 配置总览

---

## ⚙️ 配置说明

### auo 配置文件位置
`~/.auo/config.json`

### 配置格式
参考 `config/config.example.json`

### 示例配置
```json
{
  "version": "v2",
  "providers": [
    {
      "name": "anyrouter-top",
      "description": "AnyRouter Top",
      "env": {
        "ANTHROPIC_BASE_URL": "https://anyrouter.top",
        "ANTHROPIC_AUTH_TOKEN": "sk-xxxxx",
        "ANTHROPIC_MODEL": "default",
        "CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC": "1"
      }
    }
  ],
  "currentIndex": 0
}
```

---

## 🐛 故障排查

### 脚本提示 "command not found"
```bash
# 重新加载配置
source ~/.bashrc

# 或重新安装
./install.sh
```

### 所有端点都不可用
```bash
# 1. 测试网络
ping google.com

# 2. 手动测试端点
curl -I https://anyrouter.top

# 3. 查看配置
auo --list
cat ~/.auo/config.json
```

### 定时任务不执行
```bash
# 查看 crontab
crontab -l

# 查看系统日志
grep CRON /var/log/syslog

# 查看监控日志
tail ~/.auo/monitor.log
```

---

## 🔍 日志文件

- **监控日志**: `~/.auo/monitor.log`
- **守护进程日志**: `~/.auo/daemon.log`
- **守护进程 PID**: `~/.auo/daemon.pid`

### 查看日志
```bash
# 监控日志
tail -f ~/.auo/monitor.log

# 守护进程日志
tail -f ~/.auo/daemon.log

# 清理日志
> ~/.auo/monitor.log
> ~/.auo/daemon.log
```

---

## 💡 最佳实践

1. **首次使用前**运行 `auo-auto-switch` 找到可用配置
2. **遇到问题时**立即运行 `auo-auto-switch` 自动切换
3. **长时间工作**建议设置定时任务（每小时检测）
4. **端点不稳定**可使用守护进程（5-10分钟检测）
5. **定期备份**配置文件 `~/.auo/config.json`

---

## 🤝 贡献

欢迎提交 Issue 和 Pull Request！

---

## 📄 许可证

MIT License

---

## 🙏 致谢

- [auo](https://github.com/millylee/auo) - 核心配置管理工具
- [Claude Code](https://claude.com/claude-code) - Anthropic 官方 CLI

---

## 📞 支持

如有问题，请查阅相关文档或提交 Issue。

---

**更新时间：** 2025-01-20
**版本：** 1.0.0
