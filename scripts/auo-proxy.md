# auo-proxy - 智能 API 代理服务

## 功能特性

### 1. 自动故障切换
- 请求失败时自动切换到健康端点
- 对 Claude Code 完全透明，无需重启

### 2. 智能健康检查
- **定期检查**: 每 5 分钟检查当前端点（而非所有端点）
- **错误触发**: 连续 2 次错误时立即检查所有端点
- **缓存机制**: 60 秒内的检查结果会被缓存
- **切换保护**: 切换后 60 秒内跳过定期检查

### 3. 资源消耗优化
```
对比传统方案 (30秒检查所有端点):
  之前: 8640 次/天, 129600 tokens/天
  现在: ~303 次/天, ~4545 tokens/天
  减少: 96.5%
```

## 配置参数

编辑 `/home/teng/claude_code/auo-manager/scripts/auo-proxy` 的配置部分：

```python
PROXY_PORT = 18080                    # 代理监听端口
HEALTH_CHECK_INTERVAL = 300           # 定期检查间隔（秒）
HEALTH_CHECK_ON_ERROR = True          # 错误时触发检查
HEALTH_CHECK_AFTER_SWITCH = 60        # 切换后等待时间（秒）
REQUEST_TIMEOUT = 120                 # 请求超时（秒）
RATE_LIMIT_RETRY_DELAY = 60           # 429 错误等待时间（秒）
RATE_LIMIT_MAX_RETRIES = 2            # 429 错误最大重试次数
```

## 使用方法

### 1. 启动代理

```bash
# 前台运行（查看日志）
python3 /home/teng/claude_code/auo-manager/scripts/auo-proxy

# 后台运行
python3 /home/teng/claude_code/auo-manager/scripts/auo-proxy > /tmp/auo-proxy.log 2>&1 &
```

### 2. 配置 Claude Code

```bash
# 方法 1: 临时使用
export ANTHROPIC_BASE_URL="http://localhost:18080"
export ANTHROPIC_AUTH_TOKEN="dummy"  # 代理会自动替换
claude-code

# 方法 2: 添加到 auo 配置
auo --add
# Name: Local Proxy
# Base URL: http://localhost:18080
# Token: dummy
```

### 3. 管理接口

```bash
# 查看状态
curl http://localhost:18080/_proxy/status | python3 -m json.tool

# 手动切换端点
curl -X POST http://localhost:18080/_proxy/switch \
  -H "Content-Type: application/json" \
  -d '{"index": 1}'

# 重新加载配置
curl -X POST http://localhost:18080/_proxy/reload
```

## 工作原理

```
Claude Code → localhost:18080 (代理) → 自动选择健康端点
                    ↓
              智能健康检查
              ├─ 定期检查 (5分钟)
              ├─ 错误触发 (连续2次)
              └─ 缓存优化 (60秒)
```

### 健康检查逻辑

1. **定期检查** (每 5 分钟)
   - 只检查当前使用的端点
   - 如果不健康，自动切换到健康端点
   - 切换后 60 秒内跳过检查

2. **错误触发检查**
   - 连续 2 次请求失败时触发
   - 检查所有端点，找到健康的
   - 立即切换到健康端点

3. **缓存机制**
   - 60 秒内的检查结果会被缓存
   - 避免重复检查同一端点

### 故障切换流程

```
请求失败
  ↓
是 429 错误?
  ↓ 是
等待 60 秒后重试
  ↓
重试成功? → 继续
  ↓ 否（达到最大重试次数）
切换到下一个端点
  ↓
连续错误 >= 2?
  ↓ 是
触发健康检查
  ↓
找到健康端点?
  ↓ 是
自动切换
  ↓
重试请求
```

### 429 错误处理

当遇到速率限制（429 错误）时，代理会：

1. **等待重试**: 等待 60 秒（或根据 `Retry-After` 响应头）
2. **重试当前端点**: 最多重试 2 次
3. **切换端点**: 如果重试失败，切换到下一个端点

这样可以避免因临时速率限制而频繁切换端点。

## 示例场景

### 场景 1: 正常使用
```
时间    事件
00:00   启动代理，选择 cifang.xyz
00:05   定期检查 cifang.xyz: ✓
00:10   定期检查 cifang.xyz: ✓
...     正常使用，无额外检查
```

### 场景 2: 端点故障
```
时间    事件
00:00   使用 cifang.xyz
00:15   请求失败 (第1次)
00:15   请求失败 (第2次) → 触发健康检查
00:15   检查所有端点，发现 anyrouter.top 健康
00:15   自动切换到 anyrouter.top
00:15   重试请求成功
01:15   定期检查 anyrouter.top: ✓
```

### 场景 3: 速率限制 (429)
```
时间    事件
00:00   使用 cifang.xyz
00:15   请求返回 429 (速率限制)
00:15   等待 60 秒...
01:15   重试 cifang.xyz: 成功
...     继续使用 cifang.xyz
```

### 场景 4: 持续速率限制
```
时间    事件
00:00   使用 cifang.xyz
00:15   请求返回 429 (第1次)
00:15   等待 60 秒...
01:15   重试返回 429 (第2次)
01:15   等待 60 秒...
02:15   重试返回 429 (达到最大重试次数)
02:15   切换到 anyrouter.top
02:15   请求成功
```

## 优势

1. **低资源消耗**: 相比传统方案减少 96.5% 的检查次数
2. **快速响应**: 错误时立即检查，无需等待定期检查
3. **智能缓存**: 避免重复检查
4. **无缝切换**: 对 Claude Code 完全透明

## 注意事项

1. 代理需要持续运行，建议使用 systemd 或 supervisor 管理
2. 确保 ~/.auo/config.json 中配置了多个可用端点
3. 代理会自动替换认证令牌，无需在环境变量中设置真实 token
