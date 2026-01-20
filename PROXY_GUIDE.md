# AUO 代理使用指南

## 常见场景处理

### 1. 所有端点都不可用

**症状：**
```json
{
  "error": {
    "type": "proxy_error",
    "message": "所有 API 端点都不可用",
    "providers_tried": 3,
    "suggestions": [
      "检查网络连接",
      "使用 'auo --list' 查看配置的端点",
      "使用 'auo --add' 添加新的端点",
      "使用 'auo-proxy-status' 查看代理状态"
    ]
  }
}
```

**解决方案：**

1. **检查代理状态**
   ```bash
   auo-proxy-status
   ```

2. **查看健康检查结果**
   ```bash
   curl http://localhost:18080/_proxy/status | python3 -m json.tool
   ```

3. **尝试添加新端点**
   ```bash
   auo --add
   ```

4. **重启代理（有时健康检查会更新）**
   ```bash
   auo-proxy-stop
   auo-proxy-start
   ```

### 2. Cloudflare 挑战页面

**症状：**
- 请求返回 HTML 而不是 JSON
- 响应包含 "cloudflare" 或 "cf-ray" 字样
- 浏览器能访问但代理不能

**自动处理：**
代理会自动检测 Cloudflare 挑战页面并切换到下一个端点：

```
[Cloudflare] AnyRouter Top 返回挑战页面，切换端点
[Provider] 切换到 agentrouter-org
```

**日志查看：**
```bash
tail -f ~/.auo/proxy.log
```

**手动处理：**
如果自动切换后仍有问题：
```bash
# 切换到下一个端点
auo-switch --next

# 或切换到特定端点
auo-switch 2
```

### 3. 对话中快速切换端点

**场景：**
- 当前端点速度慢
- 遇到速率限制
- 想尝试不同的模型

**方法 1：使用 auo-switch**

```bash
# 查看所有可用端点
auo-switch --list

# 切换到下一个端点
auo-switch --next

# 切换到特定端点（按索引）
auo-switch 0
auo-switch 1
auo-switch 2

# 查看当前状态
auo-switch --status
```

**方法 2：使用别名（更快）**

在 `~/.bashrc` 中添加：
```bash
alias sw='auo-switch'
alias swn='auo-switch --next'
alias swl='auo-switch --list'
```

然后：
```bash
swn    # 下一个端点
sw 2   # 切换到端点 2
swl    # 列出所有端点
```

**方法 3：通过 API 切换**
```bash
curl -X POST "http://localhost:18080/_proxy/switch?index=1"
```

## 实时监控

### 查看代理日志
```bash
tail -f ~/.auo/proxy.log
```

### 查看详细状态
```bash
curl http://localhost:18080/_proxy/status | python3 -m json.tool
```

输出示例：
```json
{
  "proxy_port": 18080,
  "current_index": 2,
  "current_backend": "此方站",
  "total_providers": 3,
  "request_count": 15,
  "error_count": 2,
  "switch_count": 3,
  "health_status": {
    "0": {"name": "anyrouter-top", "healthy": true, "latency_ms": 347},
    "1": {"name": "agentrouter-org", "healthy": false, "latency_ms": 1200},
    "2": {"name": "此方站", "healthy": true, "latency_ms": 917}
  }
}
```

## 故障排除

### 代理无法启动

1. **检查端口占用**
   ```bash
   ss -tlnp | grep 18080
   ```

2. **停止旧进程**
   ```bash
   auo-proxy-stop
   pkill -f auo-proxy
   ```

3. **重新启动**
   ```bash
   auo-proxy-start
   ```

### 所有端点显示 unhealthy

1. **检查网络连接**
   ```bash
   ping 8.8.8.8
   ```

2. **手动测试端点**
   ```bash
   # 查看配置
   auo --list

   # 使用 curl 测试
   curl -X POST https://api.anyrouter.top/v1/chat/completions \
     -H "Authorization: Bearer YOUR_KEY" \
     -d '{"model":"gpt-4","messages":[{"role":"user","content":"test"}]}'
   ```

3. **降低健康检查标准**（如果需要）
   编辑 `~/claude_code/auo-manager/scripts/auo-proxy` 中的：
   ```python
   HEALTH_CHECK_TIMEOUT = 1.5  # 增加到 3.0
   ```

### 频繁切换端点

这通常是正常的，代表：
- 某个端点遇到速率限制 (429)
- 某个端点返回错误
- Cloudflare 挑战

可以通过日志查看原因：
```bash
grep "切换" ~/.auo/proxy.log
```

## 高级用法

### 强制使用特定端点

如果你想临时固定使用某个端点：

1. **切换到该端点**
   ```bash
   auo-switch 0
   ```

2. **在代码中禁用自动切换**（临时）
   编辑 `auo-proxy` 的 `handle_request` 方法，注释掉故障转移逻辑

### 添加自定义健康检查

编辑 `auo-proxy` 的 `health_check_worker` 方法：
```python
async def health_check_worker(self):
    # 添加自定义检查逻辑
    # 例如：检查特定模型是否可用
    test_data = {
        "model": "gpt-4o-mini",  # 测试特定模型
        "messages": [{"role": "user", "content": "test"}],
        "max_tokens": 5
    }
```

### 性能优化

1. **调整健康检查频率**
   ```python
   HEALTH_CHECK_INTERVAL = 30  # 改为 60 秒
   ```

2. **调整超时设置**
   ```python
   REQUEST_TIMEOUT = 30  # 增加到 60 秒
   HEALTH_CHECK_TIMEOUT = 1.5  # 增加到 3 秒
   ```

## 命令速查表

| 命令 | 功能 |
|------|------|
| `auo-proxy-start` | 启动代理 |
| `auo-proxy-stop` | 停止代理 |
| `auo-proxy-status` | 查看代理状态 |
| `auo-switch --list` | 列出所有端点 |
| `auo-switch --next` | 切换到下一个端点 |
| `auo-switch N` | 切换到端点 N |
| `auo-switch --status` | 查看当前端点 |
| `tail -f ~/.auo/proxy.log` | 查看实时日志 |

## 最佳实践

1. **定期查看日志**
   ```bash
   tail -100 ~/.auo/proxy.log
   ```

2. **配置多个端点**（至少 3 个）
   ```bash
   auo --add
   ```

3. **设置开机自启**
   在 `~/.bashrc` 添加：
   ```bash
   # 检查代理是否运行，如果没有则启动
   if ! pgrep -f "auo-proxy" > /dev/null; then
       auo-proxy-start
   fi
   ```

4. **使用别名简化操作**
   ```bash
   alias ap='auo-proxy-status'
   alias sw='auo-switch'
   alias swn='auo-switch --next'
   ```

5. **监控统计数据**
   定期检查：
   - `request_count` - 总请求数
   - `error_count` - 错误数
   - `switch_count` - 切换次数
   - 错误率 = error_count / request_count

## 集成到 Claude Code

代理已经通过 `.clauderc` 自动配置：
```json
{
  "providers": [
    {
      "name": "auo-proxy",
      "apiBase": "http://localhost:18080/v1"
    }
  ]
}
```

如果遇到问题：
1. 确保代理正在运行：`auo-proxy-status`
2. 测试连接：`curl http://localhost:18080/_proxy/status`
3. 重启 Claude Code

## 故障恢复流程

```
端点失败
  ↓
自动切换到下一个端点
  ↓
如果继续失败 → 继续切换
  ↓
所有端点失败 → 返回详细错误信息
  ↓
用户手动操作：
  1. 检查网络
  2. 添加新端点
  3. 重启代理
```
