#!/usr/bin/env python3
"""Zero-dependency HTTP/SSE MCP client for df-96 (DataFactory MCP).

Features:
- Reads connection config from `.mcp.json` (or `DF96_MCP_*` environment variables)
  without ever printing Authorization tokens or secrets.
- Supports per-run org override via `Accept-system-org` header without mutating `.mcp.json`.
- Speaks MCP Streamable HTTP (JSON-RPC 2.0 + SSE / plain JSON + `Mcp-Session-Id`).
- Performs `tools/list` schema introspection and adapts arguments safely to live schemas.
"""

from __future__ import annotations

import json
import os
import re
import sys
import urllib.error
import urllib.request
from pathlib import Path
from typing import Any


PROTOCOL_VERSION = "2024-11-05"
JSON_PAYLOAD_FIELD_PRIORITY = (
    "jobJson",
    "taskJson",
    "scheduleJson",
    "configJson",
    "payloadJson",
    "bodyJson",
    "json",
    "payload",
    "body",
    "data",
    "job",
    "task",
)
DIRTY_STATE_RE = re.compile(
    r"Duplicate\s+key\s+CheckTableVo\{[^}]*tableName='([^']+)'(?:[^}]*schemaName='([^']+)')?",
    re.IGNORECASE,
)


class McpError(RuntimeError):
    """Base error for df-96 MCP client failures."""


class McpToolNotFoundError(McpError):
    """Raised when a required tool is not registered on the df-96 MCP server."""


class McpSchemaMismatchError(McpError):
    """Raised when required live tool parameters cannot be satisfied safely."""


class GatewayAuthError(McpError):
    """Raised when the DF gateway blocks a request with 401 before reaching business logic."""


class DfBusinessError(McpError):
    """Raised when DF returns HTTP 200 / MCP success envelope with business failure."""

    def __init__(self, message: str, payload: Any = None) -> None:
        super().__init__(message)
        self.payload = payload


def find_default_mcp_config(start_dir: Path | None = None) -> Path:
    """Walk upwards from cwd and script location to locate `.mcp.json`."""
    candidates: list[Path] = []
    if start_dir is not None:
        candidates.append(start_dir.resolve())
    candidates.append(Path.cwd().resolve())
    candidates.append(Path(__file__).resolve().parent)

    seen: set[Path] = set()
    for base in candidates:
        for directory in (base, *base.parents):
            if directory in seen:
                continue
            seen.add(directory)
            mcp_file = directory / ".mcp.json"
            if mcp_file.is_file():
                return mcp_file
    # Fall back to standard repo-root expectation relative to skills/<name>/scripts/
    return Path(__file__).resolve().parents[4] / ".mcp.json"


def load_mcp_config(
    config_path: str | Path | None = None,
    *,
    server_name: str = "df-96",
    org_override: str | None = None,
) -> tuple[str, dict[str, str]]:
    """Load df-96 URL and headers from `.mcp.json` or `DF96_MCP_*` env vars."""
    env_url = os.environ.get("DF96_MCP_URL")
    env_auth = os.environ.get("DF96_MCP_AUTHORIZATION")
    env_org = os.environ.get("DF96_MCP_ORG")

    url: str | None = None
    headers: dict[str, str] = {}

    if config_path is not None or not (env_url and env_auth):
        path = Path(config_path) if config_path else find_default_mcp_config()
        if path.is_file():
            raw = json.loads(path.read_text(encoding="utf-8"))
            servers = raw.get("mcpServers") or {}
            server_cfg = servers.get(server_name)
            if not isinstance(server_cfg, dict):
                raise McpError(
                    f"MCP server '{server_name}' not found in {path}"
                )
            url = server_cfg.get("url")
            headers.update(server_cfg.get("headers") or {})
        elif not env_url:
            raise McpError(
                f"MCP config file not found: {path}. "
                "Provide --mcp-config or set DF96_MCP_URL / DF96_MCP_AUTHORIZATION."
            )

    if env_url:
        url = env_url
    if env_auth:
        headers["Authorization"] = env_auth
    if env_org and "Accept-system-org" not in headers:
        headers["Accept-system-org"] = env_org
    if org_override:
        headers["Accept-system-org"] = str(org_override)

    if not url:
        raise McpError("df-96 MCP URL is empty in config/environment")

    headers["Content-Type"] = "application/json"
    headers["Accept"] = "application/json, text/event-stream"
    return url, headers


def _get_header_ci(headers: dict[str, str], name: str) -> str | None:
    target = name.lower()
    for key, value in headers.items():
        if key.lower() == target:
            return value
    return None


def _raise_if_gateway_error(obj: dict[str, Any]) -> None:
    """Detect DF gateway business/auth errors wrapped inside HTTP 200 JSON."""
    if not isinstance(obj, dict) or obj.get("success") is not False:
        return
    detail = obj.get("errorDetail")
    if isinstance(detail, dict):
        code = str(detail.get("code") or "")
        msg = detail.get("message") or detail.get("msg") or ""
        if code == "401":
            raise GatewayAuthError(f"DF gateway error ({code}): {msg}".strip())
        raise McpError(f"DF gateway error ({code}): {msg}".strip())
    msg = obj.get("message") or obj.get("msg") or json.dumps(obj, ensure_ascii=False)[:300]
    raise McpError(f"DF gateway error: {msg}")


def parse_rpc_response(body: str, *, expected_id: int | None = None) -> dict[str, Any]:
    """Parse a JSON-RPC message from plain JSON or Server-Sent Events (SSE)."""
    stripped = body.strip()
    if not stripped:
        return {}
    if stripped.startswith("{") or stripped.startswith("["):
        parsed = json.loads(stripped)
        if isinstance(parsed, list):
            if expected_id is not None:
                for item in parsed:
                    if isinstance(item, dict) and item.get("id") == expected_id:
                        _raise_if_gateway_error(item)
                        return item
            first = parsed[0] if parsed and isinstance(parsed[0], dict) else {}
            _raise_if_gateway_error(first)
            return first
        _raise_if_gateway_error(parsed)
        return parsed

    messages: list[dict[str, Any]] = []
    data_lines: list[str] = []

    def flush_event() -> None:
        if not data_lines:
            return
        chunk = "\n".join(data_lines).strip()
        data_lines.clear()
        if not chunk or chunk == "[DONE]":
            return
        try:
            obj = json.loads(chunk)
        except ValueError:
            return
        if isinstance(obj, dict):
            messages.append(obj)

    for raw_line in body.splitlines():
        line = raw_line.rstrip("\r")
        if not line:
            flush_event()
            continue
        if line.startswith(":"):
            continue
        if line.startswith("data:"):
            data_lines.append(line[5:].lstrip(" "))
    flush_event()

    if not messages:
        raise McpError(f"Unable to parse MCP response body: {stripped[:300]}")
    if expected_id is not None:
        for msg in reversed(messages):
            if msg.get("id") == expected_id:
                return msg
    return messages[-1]


def extract_tool_text(result: dict[str, Any]) -> str:
    """Extract text payload from MCP `tools/call` result, raising on `isError`."""
    parts = [
        item.get("text", "")
        for item in (result.get("content") or [])
        if isinstance(item, dict) and item.get("type") == "text"
    ]
    text = "\n".join(parts).strip()
    if result.get("isError"):
        raise McpError(text or "MCP tool returned isError=true without message")
    return text


def decode_tool_payload(text: str, *, allow_business_error: bool = False) -> Any:
    """Decode JSON returned inside MCP text content and unwrap nested text envelopes."""
    if not text:
        return None
    try:
        parsed: Any = json.loads(text)
    except ValueError:
        return text

    # Some MCP bridges return `[{"type": "text", "text": "{...}"}]`
    if (
        isinstance(parsed, list)
        and len(parsed) == 1
        and isinstance(parsed[0], dict)
        and parsed[0].get("type") == "text"
        and isinstance(parsed[0].get("text"), str)
    ):
        try:
            parsed = json.loads(parsed[0]["text"])
        except ValueError:
            parsed = parsed[0]["text"]

    if (
        not allow_business_error
        and isinstance(parsed, dict)
        and parsed.get("success") is False
    ):
        msg = (
            parsed.get("message")
            or parsed.get("msg")
            or parsed.get("errorMsg")
            or json.dumps(parsed, ensure_ascii=False)[:400]
        )
        raise DfBusinessError(str(msg), payload=parsed)

    return parsed


def unwrap_data(payload: Any) -> Any:
    """Unwrap common DF envelopes `{success, data}` or `{content: [...]}`."""
    if isinstance(payload, dict):
        if "data" in payload and payload["data"] is not None:
            return payload["data"]
        if "content" in payload and isinstance(payload["content"], list):
            return payload["content"]
        if "records" in payload and isinstance(payload["records"], list):
            return payload["records"]
        if "list" in payload and isinstance(payload["list"], list):
            return payload["list"]
    return payload


def detect_dirty_state_conflict(
    error_message: str,
    requested_tables: list[str] | set[str],
) -> dict[str, str] | None:
    """Detect backend dirty-state duplicate-key conflicts on unrelated tables."""
    match = DIRTY_STATE_RE.search(error_message or "")
    if not match:
        return None
    conflict_table = match.group(1)
    conflict_schema = match.group(2) or ""
    requested_lower = {name.lower() for name in requested_tables}
    if conflict_table.lower() not in requested_lower:
        return {
            "conflictTable": conflict_table,
            "conflictSchema": conflict_schema,
            "reason": "backend_dirty_state_unrelated_table",
        }
    return None


def _coerce_for_schema(value: Any, prop_schema: dict[str, Any]) -> Any:
    """Coerce primitive values safely to match a tool property schema."""
    expected_type = prop_schema.get("type")
    if isinstance(expected_type, list):
        non_null = [t for t in expected_type if t != "null"]
        expected_type = non_null[0] if non_null else None

    if value is None:
        return None
    if expected_type == "string":
        if isinstance(value, (dict, list)):
            return json.dumps(value, ensure_ascii=False)
        return str(value)
    if expected_type == "integer":
        if isinstance(value, bool):
            return int(value)
        if isinstance(value, str) and value.strip().lstrip("-").isdigit():
            return int(value.strip())
        return value
    if expected_type == "boolean":
        if isinstance(value, bool):
            return value
        if isinstance(value, str):
            return value.strip().lower() in ("true", "1", "yes")
        return bool(value)
    return value


class Df96McpClient:
    """Minimal Streamable HTTP JSON-RPC client for df-96 MCP."""

    def __init__(
        self,
        url: str,
        headers: dict[str, str],
        *,
        timeout: int = 180,
        retry_gateway_401: int = 0,
        client_name: str = "df-job-auto-config-mcp",
        client_version: str = "0.1.0",
    ) -> None:
        self.url = url
        self.headers = dict(headers)
        self.timeout = timeout
        self.retry_gateway_401 = max(0, int(retry_gateway_401))
        self.client_name = client_name
        self.client_version = client_version
        self.session_id: str | None = None
        self._req_id = 0
        self._tools: dict[str, dict[str, Any]] | None = None

    @classmethod
    def from_config(
        cls,
        config_path: str | Path | None = None,
        *,
        org_override: str | None = None,
        timeout: int = 180,
        retry_gateway_401: int = 0,
    ) -> "Df96McpClient":
        url, headers = load_mcp_config(config_path, org_override=org_override)
        return cls(url, headers, timeout=timeout, retry_gateway_401=retry_gateway_401)

    def _next_id(self) -> int:
        self._req_id += 1
        return self._req_id

    def _post_rpc(
        self,
        payload: dict[str, Any],
        *,
        expected_id: int | None = None,
        expect_response: bool = True,
    ) -> tuple[dict[str, Any], dict[str, str]]:
        """POST JSON-RPC with optional explicit retry ONLY on pre-business gateway 401."""
        attempts = 1 + self.retry_gateway_401
        last_exc: Exception | None = None
        for attempt in range(attempts):
            body, resp_headers = self._post(payload, expect_response=expect_response)
            if not expect_response:
                return {}, resp_headers
            try:
                rpc = parse_rpc_response(body, expected_id=expected_id)
                return rpc, resp_headers
            except GatewayAuthError as exc:
                last_exc = exc
                if attempt + 1 < attempts:
                    print(
                        f"[df96-mcp] WARN: gateway 401 on {payload.get('method')} "
                        f"(attempt {attempt + 1}/{attempts}), retrying next upstream node...",
                        file=sys.stderr,
                    )
                    continue
                raise
        assert last_exc is not None
        raise last_exc

    def _post(
        self,
        payload: dict[str, Any],
        *,
        expect_response: bool = True,
    ) -> tuple[str, dict[str, str]]:
        req_headers = dict(self.headers)
        if self.session_id:
            req_headers["Mcp-Session-Id"] = self.session_id
        body = json.dumps(payload, ensure_ascii=False).encode("utf-8")
        req = urllib.request.Request(self.url, data=body, headers=req_headers, method="POST")
        try:
            with urllib.request.urlopen(req, timeout=self.timeout) as resp:
                resp_headers = dict(resp.headers.items())
                resp_body = resp.read().decode("utf-8", "replace")
                return resp_body, resp_headers
        except urllib.error.HTTPError as exc:
            err_body = ""
            try:
                err_body = exc.read().decode("utf-8", "replace")[:400]
            except Exception:
                pass
            if not expect_response and exc.code in (202, 204):
                return "", {}
            raise McpError(
                f"HTTP {exc.code} calling df-96 MCP ({payload.get('method')}): {err_body}"
            ) from exc
        except urllib.error.URLError as exc:
            raise McpError(f"Network error calling df-96 MCP: {exc.reason}") from exc

    def connect(self) -> dict[str, Any]:
        """Run MCP `initialize` + `notifications/initialized` handshake."""
        req_id = self._next_id()
        rpc, resp_headers = self._post_rpc(
            {
                "jsonrpc": "2.0",
                "id": req_id,
                "method": "initialize",
                "params": {
                    "protocolVersion": PROTOCOL_VERSION,
                    "capabilities": {},
                    "clientInfo": {
                        "name": self.client_name,
                        "version": self.client_version,
                    },
                },
            },
            expected_id=req_id,
        )
        session = _get_header_ci(resp_headers, "Mcp-Session-Id")
        if session:
            self.session_id = session
        if "error" in rpc:
            raise McpError(f"MCP initialize error: {rpc['error']}")

        self._post(
            {
                "jsonrpc": "2.0",
                "method": "notifications/initialized",
                "params": {},
            },
            expect_response=False,
        )
        return rpc.get("result") or {}

    def list_tools(self, *, refresh: bool = False) -> dict[str, dict[str, Any]]:
        """Fetch and cache all tool definitions via `tools/list` (paginated)."""
        if self._tools is not None and not refresh:
            return self._tools

        tools: dict[str, dict[str, Any]] = {}
        cursor: str | None = None
        while True:
            req_id = self._next_id()
            params: dict[str, Any] = {}
            if cursor:
                params["cursor"] = cursor
            rpc, _ = self._post_rpc(
                {
                    "jsonrpc": "2.0",
                    "id": req_id,
                    "method": "tools/list",
                    "params": params,
                },
                expected_id=req_id,
            )
            if "error" in rpc:
                raise McpError(f"MCP tools/list error: {rpc['error']}")
            result = rpc.get("result") or {}
            for tool in result.get("tools") or []:
                name = tool.get("name")
                if name:
                    tools[name] = tool
            cursor = result.get("nextCursor")
            if not cursor:
                break

        self._tools = tools
        return tools

    def has_tool(self, tool_name: str) -> bool:
        return tool_name in self.list_tools()

    def get_tool_schema(self, tool_name: str) -> dict[str, Any]:
        tools = self.list_tools()
        if tool_name not in tools:
            raise McpToolNotFoundError(
                f"Tool '{tool_name}' is not registered on df-96 MCP."
            )
        return tools[tool_name].get("inputSchema") or {}

    def adapt_arguments(
        self,
        tool_name: str,
        candidates: dict[str, Any] | None = None,
        *,
        raw_payload: Any = None,
        confirmed: bool = False,
        aliases: dict[str, list[str]] | None = None,
    ) -> dict[str, Any]:
        """Adapt caller arguments to the live `inputSchema` of `tool_name`.

        - Maps candidate fields and aliases only to properties declared by the live schema.
        - Serializes `raw_payload` into wrapper fields like `jobJson`/`taskJson` when expected.
        - Injects `confirmed=True` if declared by schema and caller authorized write.
        - Fails loudly with `McpSchemaMismatchError` when required live fields are missing.
        """
        schema = self.get_tool_schema(tool_name)
        properties: dict[str, Any] = schema.get("properties") or {}
        required: list[str] = list(schema.get("required") or [])
        cand = dict(candidates or {})

        if not properties:
            if raw_payload is not None and isinstance(raw_payload, dict) and not cand:
                return dict(raw_payload)
            return cand

        adapted: dict[str, Any] = {}

        # 1. Populate JSON/object wrapper fields when raw_payload is provided
        if raw_payload is not None:
            matched_wrapper = False
            for field in JSON_PAYLOAD_FIELD_PRIORITY:
                if field in properties:
                    adapted[field] = _coerce_for_schema(raw_payload, properties[field])
                    matched_wrapper = True
                    break
            if not matched_wrapper:
                json_named_fields = [
                    name
                    for name in properties
                    if "json" in name.lower() and name not in cand
                ]
                if len(json_named_fields) == 1:
                    target_field = json_named_fields[0]
                    adapted[target_field] = _coerce_for_schema(raw_payload, properties[target_field])

        # 2. Populate write-confirmation flag if declared by schema
        if "confirmed" in properties and "confirmed" not in adapted:
            if "confirmed" in cand:
                adapted["confirmed"] = _coerce_for_schema(cand["confirmed"], properties["confirmed"])
            elif confirmed:
                adapted["confirmed"] = _coerce_for_schema(True, properties["confirmed"])

        # 3. Map explicit aliases (schema_field -> list of candidate keys)
        alias_map = aliases or {}
        for prop_name, prop_schema in properties.items():
            if prop_name in adapted:
                continue
            if prop_name in cand and cand[prop_name] is not None:
                adapted[prop_name] = _coerce_for_schema(cand[prop_name], prop_schema)
                continue
            for alt_key in alias_map.get(prop_name, ()):
                if alt_key in cand and cand[alt_key] is not None:
                    adapted[prop_name] = _coerce_for_schema(cand[alt_key], prop_schema)
                    break
            if prop_name in adapted:
                continue
            if isinstance(raw_payload, dict) and prop_name in raw_payload and raw_payload[prop_name] is not None:
                adapted[prop_name] = _coerce_for_schema(raw_payload[prop_name], prop_schema)

        missing_required = [field for field in required if field not in adapted or adapted[field] is None]
        if missing_required:
            raise McpSchemaMismatchError(
                f"Tool '{tool_name}' requires fields {missing_required}, "
                f"but only resolved {sorted(adapted.keys())}. "
                f"Live schema properties: {sorted(properties.keys())}"
            )
        return adapted

    def call_tool_raw(
        self,
        tool_name: str,
        arguments: dict[str, Any] | None = None,
    ) -> dict[str, Any]:
        """Invoke `tools/call` and return the raw MCP `result` object."""
        req_id = self._next_id()
        rpc, _ = self._post_rpc(
            {
                "jsonrpc": "2.0",
                "id": req_id,
                "method": "tools/call",
                "params": {
                    "name": tool_name,
                    "arguments": arguments or {},
                },
            },
            expected_id=req_id,
        )
        if "error" in rpc:
            raise McpError(f"MCP tool '{tool_name}' RPC error: {rpc['error']}")
        return rpc.get("result") or {}

    def call_tool(
        self,
        tool_name: str,
        candidates: dict[str, Any] | None = None,
        *,
        raw_payload: Any = None,
        confirmed: bool = False,
        aliases: dict[str, list[str]] | None = None,
        allow_business_error: bool = False,
    ) -> Any:
        """Schema-aware `tools/call` returning decoded JSON/text."""
        args = self.adapt_arguments(
            tool_name,
            candidates,
            raw_payload=raw_payload,
            confirmed=confirmed,
            aliases=aliases,
        )
        result = self.call_tool_raw(tool_name, args)
        text = extract_tool_text(result)
        return decode_tool_payload(text, allow_business_error=allow_business_error)

    def inspect_tools(self, tool_names: list[str]) -> dict[str, Any]:
        """Inspect availability and live input schemas for a list of tool names."""
        all_tools = self.list_tools()
        report: dict[str, Any] = {
            "totalRegisteredTools": len(all_tools),
            "checkedCount": len(tool_names),
            "missing": [],
            "tools": {},
        }
        for name in tool_names:
            meta = all_tools.get(name)
            if not meta:
                report["missing"].append(name)
                continue
            schema = meta.get("inputSchema") or {}
            report["tools"][name] = {
                "description": (meta.get("description") or "")[:160],
                "required": schema.get("required") or [],
                "properties": {
                    k: (v.get("type") if isinstance(v, dict) else None)
                    for k, v in (schema.get("properties") or {}).items()
                },
            }
        return report
