# auo-manager 快速参考

## 安装
```bash
cd /home/teng/claude_code/auo-manager && ./install-enhanced.sh
```

## 基本使用

### 启动
```bash
auo-start                 # 代理模式（推荐）
auo-start --no-proxy      # 直连模式
```

### 代理管理
```bash
auo-proxy-start           # 启动代理
auo-proxy-stop            # 停止代理
auo-proxy-status          # 查看状态
```

### 配置管理
```bash
auo --add                 # 添加配置
auo --list                # 查看配置
auo --use 1               # 切换配置
auo --edit 1              # 编辑配置
```

### 模型管理
```bash
auo-models                # 查看可用模型
auo-select-model          # 选择模型
```

### 测试
```bash
auo-quick-test            # 快速测试端点
```

## 代理 API

### 查看状态
```bash
curl http://localhost:18080/_proxy/status | python3 -m json.tool
```

### 手动切换
```bash
curl -X POST http://localhost:18080/_proxy/switch \
  -H "Content-Type: application/json" \
  -d '{"index": 1}'
```

### 重新加载配置
```bash
curl -X POST http://localhost:18080/_proxy/reload
```

## 故障排查

### 查看日志
```bash
tail -f ~/.auo/proxy.log
```

### 检查端口
```bash
lsof -i :18080
```

### 查看进程
```bash
ps aux | grep auo-proxy
```

### 清理
```bash
auo-proxy-stop
rm -f ~/.auo/proxy.pid
```

## 配置文件

### 配置位置
```
~/.auo/config.json        # auo 配置
~/.auo/proxy.pid          # 代理 PID
~/.auo/proxy.log          # 代理日志
```

### 代理配置
```python
# 编辑 ~/.local/bin/auo-proxy
PROXY_PORT = 18080                    # 端口
HEALTH_CHECK_INTERVAL = 300           # 检查间隔（秒）
HEALTH_CHECK_ON_ERROR = True          # 错误触发
HEALTH_CHECK_AFTER_SWITCH = 60        # 切换等待（秒）
REQUEST_TIMEOUT = 120                 # 超时（秒）
```

## 工作流程

### 日常使用
```bash
# 1. 启动
auo-start

# 2. 使用 Claude Code
# 代理自动管理端点切换

# 3. 查看状态（可选）
auo-proxy-status
```

### 添加新端点
```bash
# 1. 添加配置
auo --add

# 2. 重新加载代理
curl -X POST http://localhost:18080/_proxy/reload

# 3. 查看状态
auo-proxy-status
```

### 故障处理
```bash
# 1. 查看日志
tail -f ~/.auo/proxy.log

# 2. 测试端点
auo-quick-test

# 3. 重启代理
auo-proxy-stop
auo-proxy-start
```

## 性能数据

### 资源消耗
```
传统方案: 8640 次/天, 129600 tokens/天
智能策略: ~303 次/天, ~4545 tokens/天
节省: 96.5%
```

### 内存使用
```
代理进程: ~40-50MB
```

### 延迟
```
本地代理: < 1ms
网络延迟: 取决于端点
```

## 常见问题

### Q: 代理模式和直连模式的区别？
A: 代理模式支持运行时自动切换，直连模式只在启动时选择端点。

### Q: 如何知道代理是否在工作？
A: 运行 `auo-proxy-status` 查看状态。

### Q: 代理会增加延迟吗？
A: 本地代理延迟可忽略（< 1ms）。

### Q: 如何更新？
A: 重新运行 `./install-enhanced.sh`。

## 文档

- [完整使用指南](docs/完整使用指南-v2.md)
- [代理说明](scripts/auo-proxy.md)
- [README](README-v2.md)
