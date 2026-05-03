import os
import sys

from openai import OpenAI


def read_required_env(name: str) -> str:
    value = os.getenv(name)
    if not value:
        print(f"错误：请先设置环境变量 {name}", file=sys.stderr)
        sys.exit(1)
    return value


def main() -> None:
    base_url = read_required_env("NEWAPI_BASE_URL")
    api_key = read_required_env("NEWAPI_API_KEY")
    model = read_required_env("NEWAPI_MODEL")

    client = OpenAI(api_key=api_key, base_url=base_url)

    response = client.chat.completions.create(
        model=model,
        messages=[
            {
                "role": "user",
                "content": "请用一句话解释什么是大模型 API 分发系统",
            }
        ],
    )

    print(response.choices[0].message.content)


if __name__ == "__main__":
    main()
