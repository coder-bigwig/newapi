#!/usr/bin/env bash
set -euo pipefail

: "${NEWAPI_BASE_URL:?请先设置环境变量 NEWAPI_BASE_URL，例如 http://服务器IP:3000/v1}"
: "${NEWAPI_API_KEY:?请先设置环境变量 NEWAPI_API_KEY}"
: "${NEWAPI_MODEL:?请先设置环境变量 NEWAPI_MODEL，例如 school-ai}"

curl -sS "${NEWAPI_BASE_URL%/}/chat/completions" \
  -H "Authorization: Bearer ${NEWAPI_API_KEY}" \
  -H "Content-Type: application/json" \
  -d "{
    \"model\": \"${NEWAPI_MODEL}\",
    \"messages\": [
      {
        \"role\": \"user\",
        \"content\": \"请用一句话解释什么是大模型 API 分发系统\"
      }
    ]
  }"

printf "\n"
