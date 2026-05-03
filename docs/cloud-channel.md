# 云端模型接入说明

New API 可以接入 Kimi、豆包等云端模型渠道。云端模型适合作为本地 vLLM 不可用时的备用模型，也可以用于更强模型能力的课程实验。

不要把真实云端 API Key 写入代码仓库。真实 Key 只能填写在 New API 后台渠道配置或服务器安全的环境变量系统中。

## Kimi 接入方式

在 Kimi 官方控制台创建 API Key，并查看当前可用 Endpoint 和模型 ID。

规划占位示例：

```text
API Key：KIMI_API_KEY_PLACEHOLDER
Endpoint：KIMI_ENDPOINT_PLACEHOLDER
上游模型 ID：KIMI_MODEL_ID_PLACEHOLDER
New API 对外模型名：kimi-cloud
```

在 New API 后台对应渠道菜单中新增渠道。如果当前版本提供 Kimi 专用渠道类型，优先使用专用类型；否则使用 OpenAI 兼容渠道。

请以 Kimi 官方控制台和 New API 当前版本文档为准，不要直接复制占位符。

## 豆包接入方式

在豆包或火山方舟官方控制台创建 API Key，并查看当前可用 Endpoint 和模型 ID。

规划占位示例：

```text
API Key：DOUBAO_API_KEY_PLACEHOLDER
Endpoint：DOUBAO_ENDPOINT_PLACEHOLDER
上游模型 ID：DOUBAO_MODEL_ID_PLACEHOLDER
New API 对外模型名：doubao-cloud
```

在 New API 后台对应渠道菜单中新增渠道。如果当前版本提供豆包或火山方舟专用渠道类型，优先使用专用类型；否则使用 OpenAI 兼容渠道。

请以豆包或火山方舟官方控制台和 New API 当前版本文档为准，不要直接复制占位符。

## 作为备用模型

推荐策略：

```text
优先：local-qwen / school-ai 指向本地 vLLM
备用：kimi-cloud
备用：doubao-cloud
```

当本地 vLLM 不可用时，管理员可以在 New API 后台调整 `school-ai` 的可用渠道或临时通知学生使用 `kimi-cloud`、`doubao-cloud`。

## 成本和安全

- 云端模型通常按量计费，给学生 Token 设置额度。
- 不要把云端真实 Key 发给学生。
- 定期检查云端控制台账单和 New API 调用统计。
- 云端 Key 泄露后，应立即在云端控制台禁用，并更新 New API 渠道配置。
