# newapi-student-llm-router

这是一个面向高校教学场景的“大模型 API 分发系统”项目模板。它不从零开发网关，而是基于开源 New API 部署统一入口，由管理员在后台配置本地 vLLM、Kimi、豆包等渠道，再给学生发放专属 Token。

学生只需要知道统一接口地址、自己的 API Key 和模型名，即可用 OpenAI 兼容方式调用。管理员不要把 Kimi、豆包、本地模型服务的真实密钥发给学生。

## 系统架构

```text
学生代码
   ↓
New API 统一接口
   ↓
渠道 1：本地 vLLM
渠道 2：Kimi 云端
渠道 3：豆包云端
```

推荐模型命名：

```text
school-ai        统一默认模型
local-qwen       本地 vLLM 模型
kimi-cloud       Kimi 云端模型
doubao-cloud     豆包云端模型
```

这些名称只是建议，管理员可以在 New API 后台自行调整。

## 部署前准备

建议使用 Ubuntu 服务器，提前准备：

```bash
sudo apt update
sudo apt install -y ca-certificates curl gnupg
```

安装 Docker 和 Docker Compose 插件可参考 Docker 官方文档。安装完成后检查：

```bash
docker --version
docker compose version
```

服务器需要能访问 New API 镜像仓库，并开放 `NEWAPI_PORT` 对应端口，默认是 `3000`。

## 配置环境变量

复制示例配置：

```bash
cp .env.example .env
```

编辑 `.env`：

```bash
nano .env
```

至少修改这些值：

```text
MYSQL_ROOT_PASSWORD
MYSQL_PASSWORD
REDIS_PASSWORD
SESSION_SECRET
CRYPTO_SECRET
BASE_URL
```

不要把 `.env` 提交到代码仓库。本项目已经在 `.gitignore` 中忽略 `.env`。

## 启动服务

```bash
docker compose up -d
```

查看容器状态：

```bash
docker compose ps
```

查看日志：

```bash
docker compose logs -f new-api
```

访问后台：

```text
http://服务器IP:3000
```

如果你在 `.env` 中修改了 `NEWAPI_PORT`，访问端口也要同步变化。

## 第一次登录后的配置步骤

首次进入 New API 后台后，请按照页面提示完成初始化或登录。不要在文档或代码中写死管理员账号密码，具体账号和密码以你的部署和初始化结果为准。

管理员进入后台后，建议按这个顺序配置：

1. 在 New API 后台对应菜单中检查系统基础配置。
2. 添加本地 vLLM 渠道，作为优先使用渠道。
3. 添加 Kimi、豆包等云端渠道，作为备用或指定模型渠道。
4. 配置模型名称和上游模型 ID 的映射。
5. 创建学生 Token，并设置额度、可用模型和有效期。
6. 用 `scripts/test_openai_client.py` 或学生示例做一次调用测试。
7. 检查调用日志、用量统计和错误日志。

## 添加本地 vLLM 渠道

本地 vLLM 建议提供 OpenAI 兼容地址，例如：

```text
http://服务器IP:8000/v1
```

在 New API 后台对应渠道菜单中新增渠道，类型选择 OpenAI 兼容或自定义 OpenAI 兼容类型。渠道地址填写 vLLM 的 `/v1` 地址。

示例模型映射：

```text
local-qwen => qwen
school-ai  => qwen
```

实际上游模型名以 vLLM 启动参数和 `/v1/models` 返回结果为准。

更详细说明见 [docs/vllm-local-channel.md](docs/vllm-local-channel.md)。

## 添加 Kimi 渠道

在 Kimi 官方控制台创建 API Key。不要把真实 Key 写入代码仓库，只在 New API 后台渠道配置中填写。

在 New API 后台对应渠道菜单中新增 Kimi 或 OpenAI 兼容渠道。Endpoint、模型 ID、鉴权方式以 Kimi 官方控制台和 New API 当前版本支持为准。

建议对外模型名：

```text
kimi-cloud
```

## 添加豆包渠道

在豆包或火山方舟控制台创建 API Key。不要把真实 Key 写入代码仓库，只在 New API 后台渠道配置中填写。

在 New API 后台对应渠道菜单中新增豆包、火山方舟或 OpenAI 兼容渠道。Endpoint 和模型 ID 以官方控制台为准。

建议对外模型名：

```text
doubao-cloud
```

## 创建学生 Token

管理员在 New API 后台对应 Token 菜单中为每个学生创建独立 Token。建议：

```text
名称：学生姓名或学号
额度：按课程实验需要设置
模型：只开放 school-ai 或指定课程模型
有效期：按课程周期设置
```

只把 New API 生成的 Token 发给学生，不要发云端渠道真实 Key。

如果学生 Key 泄露，应立即在后台停用该 Token，并重新生成新 Token。

## 学生 Python 调用示例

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

更完整学生说明见 [docs/student-guide.md](docs/student-guide.md)。

## 测试脚本

安装依赖：

```bash
pip install openai
```

设置环境变量：

```bash
export NEWAPI_BASE_URL="http://服务器IP:3000/v1"
export NEWAPI_API_KEY="老师发的学生 Token"
export NEWAPI_MODEL="school-ai"
```

Python SDK 测试：

```bash
python scripts/test_openai_client.py
```

curl 测试：

```bash
bash scripts/test_curl.sh
```

## 可选 Nginx 反向代理

示例配置在：

```text
deploy/nginx/newapi.conf
```

生产环境建议使用域名和 HTTPS，例如：

```text
https://llm.example.edu/v1
```

生产环境必须配置 HTTPS，避免学生 Token 在明文 HTTP 中泄露。

## 常见问题排查

### 访问不了 New API 后台

检查容器状态：

```bash
docker compose ps
docker compose logs -f new-api
```

确认服务器安全组或防火墙已经开放 `NEWAPI_PORT`。

### New API 启动失败

重点检查 `.env` 中 MySQL、Redis 密码是否为空或包含未转义的特殊字符。建议先使用字母、数字和下划线组成的强密码。

也可以检查 MySQL 和 Redis 是否健康：

```bash
docker compose ps
docker compose logs -f mysql
docker compose logs -f redis
```

### 学生调用返回 401

通常是 API Key 错误、Token 被停用、复制时多了空格，或学生使用了云端真实 Key 而不是 New API 生成的 Token。

### 学生调用返回模型不存在

检查学生请求的 `model` 是否在 New API 后台配置，并确认该学生 Token 是否允许使用该模型。

### 本地 vLLM 不通

在 New API 服务器上测试：

```bash
curl http://服务器IP:8000/v1/models
```

如果不通，先排查 vLLM 服务、端口、防火墙和模型加载日志。

### 云端渠道失败

检查云端 API Key、Endpoint、模型 ID、账户余额、网络访问和 New API 后台错误日志。云端模型可以作为本地 vLLM 不可用时的备用渠道。

## 安全提醒

- 不要提交真实 API Key。
- 不要提交 `.env`。
- 不要把管理员账号密码写进文档或代码。
- Docker Compose 中数据库和 Redis 密码必须来自 `.env`。
- 测试脚本必须从环境变量读取 Key。
- 生产环境必须使用 HTTPS。
- 学生 Key 泄露后应立即停用并重新生成。
