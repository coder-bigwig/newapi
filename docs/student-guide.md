# 学生使用说明

你只需要从老师或助教那里拿到三项信息：

```text
base_url：统一接口地址，例如 http://服务器IP:3000/v1
api_key：老师发给你的 API Key
model：模型名，例如 school-ai
```

你不需要知道后端实际使用的是本地模型、Kimi 还是豆包。所有请求都会先发到 New API，再由系统转发到可用模型渠道。

请不要泄露自己的 API Key。发现泄露后，应立即联系老师或助教停用并重新生成。

## Python OpenAI SDK 示例

安装依赖：

```bash
pip install openai
```

示例代码：

```python
from openai import OpenAI

client = OpenAI(
    api_key="这里填老师发的 API Key",
    base_url="http://服务器IP:3000/v1"
)

response = client.chat.completions.create(
    model="school-ai",
    messages=[
        {"role": "user", "content": "请解释什么是大模型推理"}
    ]
)

print(response.choices[0].message.content)
```

## requests 示例

```python
import requests

base_url = "http://服务器IP:3000/v1"
api_key = "这里填老师发的 API Key"
model = "school-ai"

response = requests.post(
    f"{base_url}/chat/completions",
    headers={
        "Authorization": f"Bearer {api_key}",
        "Content-Type": "application/json",
    },
    json={
        "model": model,
        "messages": [
            {"role": "user", "content": "请用一句话解释什么是大模型 API"}
        ],
    },
    timeout=60,
)

response.raise_for_status()
data = response.json()
print(data["choices"][0]["message"]["content"])
```

## curl 示例

```bash
curl -sS "http://服务器IP:3000/v1/chat/completions" \
  -H "Authorization: Bearer 这里填老师发的APIKey" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "school-ai",
    "messages": [
      {"role": "user", "content": "请用一句话解释什么是大模型 API"}
    ]
  }'
```

## 常见错误

### 401 或未授权

通常是 API Key 写错、复制时多了空格，或者 Key 已被停用。

### 模型不存在

检查 `model` 是否和老师给的完全一致，例如 `school-ai`。

### 请求超时

可能是模型正在排队、本地模型暂时不可用，或网络不稳定。稍后重试；如果持续失败，联系老师或助教。
