"""可选本地令牌认证 + 角色（P2，默认关闭）。

- 单令牌：`METRICS_AUTH_TOKEN`，默认 admin；可用 `METRICS_AUTH_ROLE` 指定角色。
- 多令牌：`METRICS_AUTH_TOKENS` JSON：
  `{"token-a": {"actor": "alice", "role": "reviewer"}, "token-b": "operator"}`
- 角色：viewer（只读）、operator（生成/质控/索引等）、reviewer（审批/交付/问题）、admin（全部）。
- 未启用认证时保持本地信任（admin）。
"""

from __future__ import annotations

import hmac
import json
import os
from pathlib import Path

ROLES = {"viewer", "operator", "reviewer", "admin"}
REVIEWER_SUFFIXES = ("/approvals", "/deliver")


class AuthConfig:
    def __init__(
        self,
        token: str | None = None,
        tokens: dict | None = None,
        role: str = "",
        tokens_file: str | None = None,
    ):
        self._explicit_token = token
        self._explicit_tokens = tokens
        self._role = role
        self.tokens_file = os.fspath(tokens_file) if tokens_file else ""
        self._tokens: dict[str, dict[str, str]] = {}
        self._file_mtime: float | None = None
        self._file_configured = False
        self._reload_from_file()

    def _build_tokens(self, raw_tokens: dict | None) -> dict[str, dict[str, str]]:
        built: dict[str, dict[str, str]] = {}
        for key, value in (raw_tokens or {}).items():
            if isinstance(value, str):
                info = {"actor": "local", "role": value}
            elif isinstance(value, dict):
                info = {"actor": str(value.get("actor") or "local"), "role": str(value.get("role") or "viewer")}
            else:
                continue
            if info["role"] not in ROLES:
                info["role"] = "viewer"
            built[str(key)] = info
        return built

    def _reload_from_file(self) -> None:
        if not self.tokens_file:
            self._tokens = self._build_tokens(self._tokens_from_env())
            return
        path = Path(self.tokens_file)
        if not path.is_file():
            self._file_configured = False
            self._tokens = self._build_tokens(self._tokens_from_env())
            return
        try:
            mtime = path.stat().st_mtime
            if self._file_mtime == mtime and self._file_configured:
                return
            data = json.loads(path.read_text(encoding="utf-8"))
            self._tokens = self._build_tokens(data if isinstance(data, dict) else {})
            self._file_mtime = mtime
            self._file_configured = True
        except (OSError, ValueError):
            # 配置文件损坏时保持上一次有效令牌，避免意外放行
            if not self._file_configured:
                self._tokens = {}
                self._file_configured = True

    def _tokens_from_env(self) -> dict:
        if self._explicit_tokens is not None:
            return self._explicit_tokens
        raw = os.environ.get("METRICS_AUTH_TOKENS", "").strip()
        if raw:
            try:
                return json.loads(raw)
            except ValueError:
                return {}
        single = (self._explicit_token if self._explicit_token is not None else os.environ.get("METRICS_AUTH_TOKEN", "")).strip()
        if single:
            return {
                single: {
                    "actor": os.environ.get("METRICS_AUTH_ACTOR", "local"),
                    "role": self._role or os.environ.get("METRICS_AUTH_ROLE", "admin"),
                }
            }
        return {}

    def _maybe_reload(self) -> None:
        if self.tokens_file:
            self._reload_from_file()

    @property
    def enabled(self) -> bool:
        self._maybe_reload()
        return bool(self._tokens) or self._file_configured

    def identity(self, headers) -> dict[str, str] | None:
        self._maybe_reload()
        if not self.enabled:
            actor = str(headers.get("X-Actor") or "local").strip() or "local"
            return {"actor": actor, "role": "admin"}
        supplied = ""
        authorization = str(headers.get("Authorization") or "")
        if authorization.lower().startswith("bearer "):
            supplied = authorization[7:].strip()
        if not supplied:
            supplied = str(headers.get("X-Auth-Token") or "").strip()
        if not supplied:
            return None
        for token, info in self._tokens.items():
            if hmac.compare_digest(supplied, token):
                return {"actor": info["actor"], "role": info["role"]}
        return None

    def authorized(self, headers) -> bool:
        return self.identity(headers) is not None

    def can(self, identity: dict[str, str] | None, method: str, path: str) -> bool:
        if identity is None:
            return False
        if not self.enabled:
            return True
        role = identity.get("role") or "viewer"
        method = method.upper()
        if method == "GET":
            return role in ROLES
        if role == "admin":
            return True
        if role == "viewer":
            return False
        reviewer_action = path.startswith("/api/cases/") and path.rstrip("/").endswith(REVIEWER_SUFFIXES)
        reviewer_action = reviewer_action or path.startswith("/api/issues/")
        if role == "reviewer":
            return reviewer_action
        if role == "operator":
            return not reviewer_action
        return False

    @staticmethod
    def actor(headers) -> str:
        return str(headers.get("X-Actor") or "local").strip() or "local"
