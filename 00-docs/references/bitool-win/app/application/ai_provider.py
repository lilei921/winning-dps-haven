"""可选 OpenAI-compatible 模型接入（P2-07，默认关闭）。

默认不调用任何外部服务；只有同时设置：
- METRICS_AI_ENABLED=1
- METRICS_AI_ENDPOINT（完整 /chat/completions 或 base URL）
- METRICS_AI_MODEL
时才会发请求。发送内容仅包含 Issue 的 cause_code/layer/数量，不含 SQL、字段明细或患者数据。
"""

from __future__ import annotations

import json
import os
import urllib.error
import urllib.request
from dataclasses import dataclass
from typing import Any, Callable


@dataclass(frozen=True)
class LLMConfig:
    enabled: bool = False
    endpoint: str = ""
    api_key: str = ""
    model: str = ""
    timeout: int = 30

    @classmethod
    def from_env(cls) -> "LLMConfig":
        enabled = os.environ.get("METRICS_AI_ENABLED", "").strip() in {"1", "true", "yes"}
        endpoint = os.environ.get("METRICS_AI_ENDPOINT", "").strip()
        model = os.environ.get("METRICS_AI_MODEL", "").strip()
        return cls(
            enabled=enabled and bool(endpoint) and bool(model),
            endpoint=endpoint,
            api_key=os.environ.get("METRICS_AI_API_KEY", "").strip(),
            model=model,
            timeout=max(5, int(os.environ.get("METRICS_AI_TIMEOUT", "30") or 30)),
        )

    def completions_url(self) -> str:
        base = self.endpoint.rstrip("/")
        if base.endswith("/chat/completions"):
            return base
        return base + "/chat/completions"


class OpenAICompatibleProvider:
    def __init__(self, config: LLMConfig, opener: Callable[..., Any] | None = None):
        self.config = config
        self.opener = opener or urllib.request.urlopen

    @property
    def enabled(self) -> bool:
        return self.config.enabled

    def complete(self, messages: list[dict[str, str]]) -> str:
        if not self.enabled:
            raise RuntimeError("模型未启用")
        payload = json.dumps(
            {"model": self.config.model, "messages": messages, "temperature": 0.2},
            ensure_ascii=False,
        ).encode("utf-8")
        headers = {"Content-Type": "application/json"}
        if self.config.api_key:
            headers["Authorization"] = f"Bearer {self.config.api_key}"
        request = urllib.request.Request(self.config.completions_url(), data=payload, headers=headers, method="POST")
        try:
            with self.opener(request, timeout=self.config.timeout) as response:
                body = response.read().decode("utf-8")
        except (urllib.error.URLError, TimeoutError) as exc:
            raise RuntimeError(f"模型请求失败: {exc}") from exc
        try:
            data = json.loads(body)
            return str(data["choices"][0]["message"]["content"]).strip()
        except (ValueError, KeyError, IndexError, TypeError) as exc:
            raise RuntimeError("模型响应格式不支持") from exc


def attribution_messages(summary: dict[str, Any]) -> list[dict[str, str]]:
    payload = {
        "case_id": summary.get("case_id"),
        "open_issues": summary.get("open_issues"),
        "groups": [
            {
                "cause_code": item.get("cause_code"),
                "count": item.get("count"),
                "layers": item.get("layers"),
                "severity": item.get("severity"),
            }
            for item in summary.get("recommendations", [])
        ],
    }
    return [
        {
            "role": "system",
            "content": "你是 BI 指标交付质量助手。只根据给定的失败分组，给出简短、可执行的归因分析和修复顺序；不要编造字段名，不要输出 SQL。",
        },
        {"role": "user", "content": json.dumps(payload, ensure_ascii=False)},
    ]
