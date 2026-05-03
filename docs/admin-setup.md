# 管理员配置手册

本文面向课程管理员或助教，说明如何在 New API 后台完成渠道、Token、额度和日志管理。

## 后台登录

部署完成后访问：

```text
http://服务器IP:3000
```

如果你修改了 `.env` 中的 `NEWAPI_PORT`，请使用对应端口。

首次进入后台时，根据页面提示完成初始化或登录。不要把管理员账号密码写入 README、教学文档或代码仓库。

## 渠道配置逻辑

New API 的核心是“学生请求统一入口，后台按渠道转发”。

```text
学生 Token + model
   ↓
New API
   ↓
匹配可用渠道
   ↓
转发到本地 vLLM、Kimi、豆包等上游服务
```

建议配置顺序：

1. 先添加本地 vLLM 渠道。
2. 再添加 Kimi、豆包等云端渠道。
3. 给每个渠道配置可用模型。
4. 给学生 Token 限定可用模型和额度。
5. 做一次 OpenAI 兼容调用测试。

后台菜单名称可能随 New API 版本变化。如果具体按钮名称不同，请在 New API 后台对应的渠道、模型、Token、日志菜单中完成配置。

## 添加本地 vLLM 渠道

本地 vLLM 应以 OpenAI 兼容 API 方式提供服务，例如：

```text
http://服务器IP:8000/v1
```

在 New API 后台对应渠道菜单中新增渠道：

```text
渠道类型：OpenAI 兼容或自定义 OpenAI 兼容
渠道地址：http://服务器IP:8000/v1
API Key：如果 vLLM 启动时没有启用鉴权，可按 New API 当前版本要求留空或填占位值
模型：local-qwen、school-ai
```

模型映射示例：

```text
school-ai  => qwen
local-qwen => qwen
```

`qwen` 只是示例，上游模型名以 vLLM 实际启动参数和 `/v1/models` 返回结果为准。

## 添加 Kimi 渠道

在 Kimi 官方控制台创建 API Key，只把真实 Key 填到 New API 后台渠道配置中，不要写入仓库。

配置时使用占位信息规划：

```text
API Key：KIMI_API_KEY_PLACEHOLDER
Endpoint：以 Kimi 官方控制台为准
上游模型 ID：以 Kimi 官方控制台为准
对外模型名：kimi-cloud
```

如果 New API 当前版本有专门的 Kimi 渠道类型，优先使用该类型；否则使用 OpenAI 兼容渠道，并按官方文档填写 Endpoint 和模型 ID。

## 添加豆包渠道

在豆包或火山方舟控制台创建 API Key，只把真实 Key 填到 New API 后台渠道配置中，不要写入仓库。

配置时使用占位信息规划：

```text
API Key：DOUBAO_API_KEY_PLACEHOLDER
Endpoint：以豆包或火山方舟官方控制台为准
上游模型 ID：以官方控制台为准
对外模型名：doubao-cloud
```

如果 New API 当前版本有专门的豆包或火山方舟渠道类型，优先使用该类型；否则使用 OpenAI 兼容渠道。

## Token 配置逻辑

每个学生应拥有独立 Token。不要多人共用一个 Token，否则无法准确统计用量，也无法只停用某个学生。

建议命名：

```text
student-学号
course-课程名-学号
```

建议给 Token 设置：

```text
额度
有效期
可用模型
可用分组
备注
```

具体字段名称以 New API 后台当前版本为准。

## 学生 Key 如何生成

在 New API 后台对应 Token 菜单中新建 Token。生成后只复制 New API 给出的 Token 给学生。

发给学生的信息应只有：

```text
base_url=http://服务器IP:3000/v1
api_key=New API 生成的学生 Token
model=school-ai
```

不要把本地 vLLM、Kimi、豆包等上游真实密钥发给学生。

## 如何设置额度

额度应按课程实验目标设置。建议先小额度试运行，再根据课程人数和模型成本调整。

示例策略：

```text
课堂演示：低额度，短有效期
课程实验：按实验周期设置额度
课程项目：单独给项目组配置额度
```

如果使用云端模型，额度要结合云端实际费用和学校预算设置。

## 如何设置可用模型

建议默认只开放统一模型名：

```text
school-ai
```

管理员可在后台把 `school-ai` 映射到本地 vLLM，也可以在本地不可用时切换到 Kimi 或豆包。

需要区分模型时再开放：

```text
local-qwen
kimi-cloud
doubao-cloud
```

这些名字可以调整，但课程文档、测试脚本和学生示例中的 `model` 要保持一致。

## 如何查看调用日志

在 New API 后台对应日志或统计菜单中查看：

```text
请求时间
学生 Token 或用户
模型名
消耗额度
上游渠道
错误信息
```

排查问题时，先确认是学生 Token 问题、模型权限问题，还是上游渠道失败。

## 如何停用某个学生 Key

当学生退课、超额、Key 泄露或存在异常调用时，在 New API 后台对应 Token 菜单中停用该 Token。

停用后，该学生原 Key 应无法继续调用。需要恢复时，建议重新生成一个新 Token，而不是继续使用泄露过的旧 Token。

## 如何处理学生超额使用

处理流程：

1. 在后台查看该 Token 的调用日志和额度消耗。
2. 判断是否正常实验使用。
3. 如果是正常使用，可以追加额度或延长有效期。
4. 如果是异常请求，先停用 Token。
5. 与学生确认 Key 是否泄露。
6. 必要时重新生成 Token，并降低额度或限制模型。

## 如何处理某个云端渠道失败

云端渠道失败时，按顺序检查：

```text
API Key 是否有效
Endpoint 是否正确
模型 ID 是否正确
云端账户是否欠费或超限
服务器是否能访问云端接口
New API 后台错误日志
```

如果本地 vLLM 正常，可以临时把 `school-ai` 切回本地渠道。如果本地不可用，可以把 Kimi 或豆包作为备用模型。

## 运维建议

- 定期备份 MySQL 数据卷。
- 定期检查 New API、MySQL、Redis 日志。
- 生产环境使用 HTTPS。
- 不要把 `.env`、真实 API Key、管理员密码提交到仓库。
- 为不同课程或班级使用不同 Token 策略。
