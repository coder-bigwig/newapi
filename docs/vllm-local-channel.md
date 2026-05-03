# 本地 vLLM 接入说明

vLLM 是一个高性能大模型推理服务，可以把学校服务器上的本地模型以 OpenAI 兼容 API 形式暴露出来。New API 可以把 vLLM 当作一个上游渠道，学生仍然使用统一的 OpenAI 兼容接口调用。

## 启动 vLLM OpenAI 兼容服务

示例模型路径：

```text
/data/models/qwen
```

示例启动命令：

```bash
python -m vllm.entrypoints.openai.api_server \
  --host 0.0.0.0 \
  --port 8000 \
  --model /data/models/qwen \
  --served-model-name qwen
```

启动后，OpenAI 兼容地址为：

```text
http://服务器IP:8000/v1
```

检查模型列表：

```bash
curl http://服务器IP:8000/v1/models
```

如果返回模型列表，说明 vLLM OpenAI 兼容接口可访问。

## 在 New API 中配置 vLLM 渠道

在 New API 后台对应渠道菜单中新增渠道：

```text
渠道类型：OpenAI 兼容或自定义 OpenAI 兼容
渠道地址：http://服务器IP:8000/v1
API Key：如果 vLLM 未启用鉴权，可按 New API 当前版本要求留空或填占位值
```

模型配置建议：

```text
对外模型名：local-qwen
上游模型名：qwen
```

也可以把统一默认模型映射到本地模型：

```text
对外模型名：school-ai
上游模型名：qwen
```

这里的 `qwen` 来自 vLLM 启动参数 `--served-model-name qwen`。如果你改了该参数，New API 里的上游模型名也要同步修改。

## 学生调用效果

学生只需要调用：

```text
base_url=http://服务器IP:3000/v1
model=school-ai
```

学生不需要知道后端实际转发到了：

```text
http://服务器IP:8000/v1
```

## 本地 vLLM 不通时如何排查

### 1. 检查 vLLM 进程

```bash
ps aux | grep vllm
```

### 2. 检查端口监听

```bash
ss -lntp | grep 8000
```

### 3. 检查模型列表

```bash
curl http://服务器IP:8000/v1/models
```

### 4. 在 New API 服务器上测试连通性

如果 New API 和 vLLM 不在同一台机器，必须在 New API 所在服务器上测试：

```bash
curl http://vLLM服务器IP:8000/v1/models
```

### 5. 检查防火墙和安全组

确认 vLLM 服务器开放了 `8000` 端口，并允许 New API 服务器访问。

### 6. 检查模型名映射

如果学生报“模型不存在”，检查：

```text
学生请求 model
New API 对外模型名
New API 上游模型名
vLLM --served-model-name
```

这几个名称需要按你的映射关系对应起来。

### 7. 检查 GPU 和模型加载

如果 vLLM 启动失败，查看 vLLM 日志，重点检查：

```text
GPU 显存是否足够
模型路径是否存在
模型格式是否受支持
CUDA 环境是否正常
```
