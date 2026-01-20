# auo-manager - 智能 API 管理工具

一个增强的 auo 管理工具集，提供智能代理、自动故障切换、健康检查等功能。

## 🚀 核心特性

### 智能代理模式
- ✅ 本地代理服务，自动管理多个 API 端点
- ✅ 请求失败时自动切换到健康端点
- ✅ 智能健康检查，减少 **96.5%** 的资源消耗
- ✅ 对 Claude Code 完全透明，无需重启

### 资源优化
```
传统方案: 8640 次/天, 129600 tokens/天
智能策略: ~303 次/天, ~4545 tokens/天
节省: 96.5%
```

### 管理工具
- 代理服务管理（启动/停止/状态）
- 模型查看和选择
- 端点快速测试

## 📦 安装

```bash
cd /home/teng/claude_code/auo-manager
./install-enhanced.sh
```

## 🎯 快速开始

### 1. 配置 API 端点

```bash
auo --add
```

### 2. 启动代理模式

```bash
auo-start
```

代理会自动：
- 启动本地代理服务
- 测试所有端点健康状态
- 选择最佳端点
- 配置 Claude Code 使用代理

### 3. 查看状态

```bash
auo-proxy-status
```

输出示例：
```
=== auo-proxy 状态 ===

✓ 代理正在运行
  PID: 12345
  端口: 18080
  内存使用: 45MB

代理状态:
  当前端点: 此方站
  请求次数: 127
  错误次数: 3
  切换次数: 1

端点健康状态:
  [0] anyrouter-top: ✗ 不可用
  [1] agentrouter-org: ✗ 不可用
  [2] 此方站: ✓ 2970ms
```

## 📚 可用命令

| 命令 | 说明 |
|------|------|
| `auo-start` | 智能启动（代理模式） |
| `auo-start --no-proxy` | 直连模式启动 |
| `auo-proxy-start` | 启动代理服务 |
| `auo-proxy-stop` | 停止代理服务 |
| `auo-proxy-status` | 查看代理状态 |
| `auo-models` | 查看可用模型 |
| `auo-select-model` | 选择模型 |
| `auo-quick-test` | 快速测试端点 |

## 🏗️ 架构

### 代理模式

```
Claude Code
    ↓
localhost:18080 (代理)
    ↓
智能选择健康端点
    ├─ cifang.xyz
    ├─ anyrouter.top
    └─ agentrouter.org
```

### 健康检查策略

1. **定期检查** (每 5 分钟)
   - 只检查当前使用的端点
   - 如果不健康，自动切换

2. **错误触发检查**
   - 连续 2 次请求失败时触发
   - 检查所有端点，找到健康的
   - 立即切换

3. **缓存机制**
   - 60 秒内的检查结果会被缓存
   - 避免重复检查

## 💡 使用场景

### 场景 1: 日常使用

```bash
# 启动代理模式
auo-start

# 正常使用，代理自动管理
# 无需关心端点切换
```

### 场景 2: 端点故障自动切换

```
时间    事件
00:00   使用 cifang.xyz
00:15   请求失败 (第1次)
00:15   请求失败 (第2次) → 触发健康检查
00:15   自动切换到 anyrouter.top
00:15   重试请求成功
```

### 场景 3: 手动管理

```bash
# 查看所有配置
auo --list

# 手动切换端点
curl -X POST http://localhost:18080/_proxy/switch \
  -H "Content-Type: application/json" \
  -d '{"index": 1}'

# 重新加载配置
curl -X POST http://localhost:18080/_proxy/reload
```

## 🔧 高级配置

### 自定义代理参数

编辑 `~/.local/bin/auo-proxy`:

```python
PROXY_PORT = 18080                    # 代理监听端口
HEALTH_CHECK_INTERVAL = 300           # 定期检查间隔（秒）
HEALTH_CHECK_ON_ERROR = True          # 错误时触发检查
HEALTH_CHECK_AFTER_SWITCH = 60        # 切换后等待时间（秒）
REQUEST_TIMEOUT = 120                 # 请求超时（秒）
```

### 开机自启动

```bash
# 创建 systemd 服务
cat > ~/.config/systemd/user/auo-proxy.service << 'EOF'
[Unit]
Description=auo-proxy service
After=network.target

[Service]
Type=simple
ExecStart=/home/teng/.local/bin/auo-proxy-start
ExecStop=/home/teng/.local/bin/auo-proxy-stop
Restart=on-failure
RestartSec=10

[Install]
WantedBy=default.target
EOF

# 启用服务
systemctl --user enable auo-proxy
systemctl --user start auo-proxy
```

## 📖 文档

- [完整使用指南](docs/完整使用指南-v2.md)
- [代理说明](scripts/auo-proxy.md)

## 🐛 故障排查

### 代理无法启动

```bash
# 检查端口占用
lsof -i :18080

# 查看日志
tail -f ~/.auo/proxy.log

# 手动测试
python3 ~/.local/bin/auo-proxy
```

### 端点全部不可用

```bash
# 测试端点
auo-quick-test

# 检查配置
cat ~/.auo/config.json
```

## 🎉 特性对比

| 特性 | 传统方式 | 代理模式 |
|------|---------|---------|
| 故障切换 | 需要重启 | 自动切换 |
| 健康检查 | 启动时 | 智能检查 |
| 资源消耗 | 高 | 低 (-96.5%) |
| 管理复杂度 | 手动 | 自动 |
| 响应速度 | 慢 | 快 |

## 📝 更新日志

### v2.0 (2026-01-20)
- ✨ 新增智能代理模式
- ✨ 自动故障切换
- ✨ 智能健康检查（减少 96.5% 资源消耗）
- ✨ 代理管理命令
- ✨ 完整的安装脚本
- 📚 完善的文档

## 📄 许可

MIT License

## 🤝 贡献

欢迎提交问题和改进建议！
