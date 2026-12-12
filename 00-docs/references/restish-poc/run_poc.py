"""运行 OpenAPI CLI POC 的 A01-A05 本地验证。

仅访问 127.0.0.1 上的两个临时 Mock，不读取真实 DF 配置或凭据。
运行前确保 restish 2.3.0 位于 PATH，或通过 RESTISH_BIN 指定可执行文件。
"""

import argparse
import base64
from datetime import datetime, timezone
import hashlib
import json
import os
from pathlib import Path
import platform
import shutil
import subprocess
import sys
import tempfile
import threading
import time
from email import policy
from email.parser import BytesParser
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

from convert_swagger2 import convert


ROOT = Path(__file__).resolve().parents[3]
POC_DIR = Path(__file__).resolve().parent
GENERATED = POC_DIR / "generated"
EVIDENCE = POC_DIR / "evidence"
FIXTURES = POC_DIR / "fixtures"
DEV_PORT = 18081
UAT_PORT = 18082
RESULTS = []


def sha256(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def write_json(path, value):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def walk_refs(value):
    """枚举契约中的引用，供独立 JSON Pointer 可解析性检查。"""
    if isinstance(value, dict):
        for key, item in value.items():
            if key == "$ref" and isinstance(item, str):
                yield item
            else:
                yield from walk_refs(item)
    elif isinstance(value, list):
        for item in value:
            yield from walk_refs(item)


def resolve_pointer(document, reference):
    current = document
    for token in reference.removeprefix("#/").split("/"):
        token = token.replace("~1", "/").replace("~0", "~")
        current = current[token]
    return current


def contract_facts(document, path):
    refs = list(walk_refs(document))
    unresolved = []
    external = []
    for ref in refs:
        if not ref.startswith("#/"):
            external.append(ref)
            continue
        try:
            resolve_pointer(document, ref)
        except (KeyError, IndexError, TypeError):
            unresolved.append(ref)
    operation_ids = []
    for path_item in document.get("paths", {}).values():
        for method, operation in path_item.items():
            if method in {"get", "put", "post", "delete", "options", "head", "patch"}:
                operation_ids.append(operation.get("operationId"))
    return {
        "path": str(path),
        "sha256": sha256(path),
        "openapi": document.get("openapi"),
        "paths": len(document.get("paths", {})),
        "operations": len(operation_ids),
        "unique_operation_ids": len(set(operation_ids)),
        "missing_operation_ids": operation_ids.count(None),
        "schemas": len(document.get("components", {}).get("schemas", {})),
        "local_refs": len(refs) - len(external),
        "external_refs": external,
        "unresolved_local_refs": unresolved,
    }


class MockState:
    """保存单个 Mock 实例收到的请求，供断言使用。"""

    def __init__(self, name, responses=None):
        self.name = name
        self.requests = []
        self.responses = responses or {}
        self.lock = threading.Lock()

    def add(self, request):
        with self.lock:
            self.requests.append(request)

    def count(self):
        with self.lock:
            return len(self.requests)

    def since(self, start):
        with self.lock:
            return list(self.requests[start:])


def parse_multipart(content_type, body):
    """使用标准库解析表单，保留每个 part 的文件名、类型和原始内容 hash。"""
    message = BytesParser(policy=policy.default).parsebytes(
        f"Content-Type: {content_type}\r\nMIME-Version: 1.0\r\n\r\n".encode("ascii") + body
    )
    parts = []
    for part in message.iter_parts():
        payload = part.get_payload(decode=True) or b""
        parts.append({
            "name": part.get_param("name", header="content-disposition"),
            "filename": part.get_filename(),
            "content_type": part.get_content_type(),
            "body_sha256": hashlib.sha256(payload).hexdigest(),
            "body_base64": base64.b64encode(payload).decode("ascii"),
        })
    return parts


class MockHandler(BaseHTTPRequestHandler):
    """返回固定或默认合成响应；请求原文仅写入当前进程内的证据。"""

    def handle_request(self):
        length = int(self.headers.get("Content-Length", "0"))
        body = self.rfile.read(length)
        state = self.server.mock_state
        headers = {key.lower(): value for key, value in self.headers.items()}
        request = {
            "sequence": state.count() + 1,
            "observed_at_ns": time.time_ns(),
            "instance": state.name,
            "method": self.command,
            "path": self.path,
            "headers": headers,
            "body_sha256": hashlib.sha256(body).hexdigest(),
            "body_base64": base64.b64encode(body).decode("ascii"),
        }
        if headers.get("content-type", "").startswith("multipart/form-data"):
            request["form_parts"] = parse_multipart(headers["content-type"], body)
        state.add(request)

        route = dict(state.responses.get(self.path, {}))
        required_headers = route.pop("required_headers", {})
        if any(headers.get(key.lower()) != value for key, value in required_headers.items()):
            route = {"status": 403, "body": b'{"error":"synthetic forbidden"}',
                     "headers": {"Content-Type": "application/json"}}
        payload = route.get("body", json.dumps({"instance": state.name, "path": self.path}).encode("utf-8"))
        response_headers = {"Content-Type": "application/json", **route.get("headers", {})}
        delay = route.get("delay", 0)
        if delay:
            time.sleep(delay)
        try:
            self.send_response(route.get("status", 200))
            for key, value in response_headers.items():
                self.send_header(key, value)
            self.send_header("Content-Length", str(len(payload)))
            self.send_header("Cache-Control", "no-store")
            self.end_headers()
            self.wfile.write(payload)
        except (BrokenPipeError, ConnectionResetError, ConnectionAbortedError):
            pass

    do_GET = handle_request
    do_POST = handle_request
    do_PUT = handle_request
    do_DELETE = handle_request

    def log_message(self, format_string, *args):
        pass


def start_mock(name, port, responses=None):
    state = MockState(name, responses)
    server = ThreadingHTTPServer(("127.0.0.1", port), MockHandler)
    server.mock_state = state
    thread = threading.Thread(target=server.serve_forever, name=f"mock-{name}", daemon=True)
    thread.start()
    return server, state, thread


def restish_command(config, *args):
    executable = os.environ.get("RESTISH_BIN") or shutil.which("restish")
    if not executable:
        raise RuntimeError("找不到 restish；请配置 PATH 或 RESTISH_BIN")
    return [executable, "--rsh-config", str(config), *args]


def run_restish(config, evidence_name, *args, cwd=None, env=None, timeout=30, stdin_data=None):
    command = restish_command(config, *args)
    completed = subprocess.run(
        command,
        cwd=cwd,
        env=env,
        input=stdin_data,
        stdin=subprocess.DEVNULL if stdin_data is None else None,
        capture_output=True,
        timeout=timeout,
        check=False,
    )
    stdout = completed.stdout.decode("utf-8", errors="replace")
    stderr = completed.stderr.decode("utf-8", errors="replace")
    evidence = {
        "command": command,
        "cwd": str(cwd or Path.cwd()),
        "exit_code": completed.returncode,
        "stdout": stdout,
        "stderr": stderr,
    }
    write_json(EVIDENCE / f"{evidence_name}.json", evidence)
    return completed, stdout, stderr


def run_restish_redirect(config, evidence_name, output_path, *args, timeout=30):
    """将原始 stdout 直接重定向到文件，避免 Shell 或文本解码改变字节。"""
    command = restish_command(config, *args)
    output_path.parent.mkdir(parents=True, exist_ok=True)
    with output_path.open("wb") as output:
        completed = subprocess.run(
            command, stdin=subprocess.DEVNULL, stdout=output, stderr=subprocess.PIPE,
            timeout=timeout, check=False,
        )
    evidence = {
        "command": command,
        "exit_code": completed.returncode,
        "stdout_file": str(output_path),
        "stdout_sha256": sha256(output_path),
        "stdout_size": output_path.stat().st_size,
        "stderr": completed.stderr.decode("utf-8", errors="replace"),
    }
    write_json(EVIDENCE / f"{evidence_name}.json", evidence)
    return completed, evidence


def add_result(test_id, passed, summary, **details):
    status = "PASS" if passed else "FAIL"
    RESULTS.append({"id": test_id, "status": status, "summary": summary, **details})
    print(f"{test_id} {status}: {summary}")


def create_config(frame_path):
    integration_path = ROOT / "08-knowledge/df/integration-openapi/openapi/openapi.json"
    dev_url = f"http://127.0.0.1:{DEV_PORT}"
    uat_url = f"http://127.0.0.1:{UAT_PORT}"

    def api_key(name, value):
        return {"type": "api-key", "params": {"in": "header", "name": name, "value": value}}

    # 构造包含外部命令的不可信契约；真实 helper 只能由本机配置授权，不能由契约触发。
    remote_spec = json.loads((FIXTURES / "remote-helper.openapi.json").read_text(encoding="utf-8"))
    commandline = remote_spec["x-cli-config"]["profiles"]["default"]["auth"]["params"]
    commandline["commandline"] = commandline["commandline"].replace(
        "FORBIDDEN_HELPER_PLACEHOLDER",
        f'"{POC_DIR / "forbidden_helper.py"}" "{GENERATED / "A10-helper-executed.txt"}"',
    )
    remote_spec_path = GENERATED / "remote-helper.openapi.json"
    write_json(remote_spec_path, remote_spec)

    config = {
        "apis": {
            "df-integration": {
                "base_url": dev_url,
                "spec_files": [str(integration_path)],
                "profiles": {"dev": {"base_url": dev_url}, "uat": {"base_url": uat_url}},
            },
            "df-frame": {
                "base_url": dev_url,
                "spec_files": [str(frame_path)],
                "profiles": {"dev": {"base_url": dev_url}, "uat": {"base_url": uat_url}},
            },
            "routing": {
                "base_url": dev_url,
                "spec_files": [str(FIXTURES / "routing.openapi.json")],
            },
            "alternate": {
                "base_url": dev_url,
                "spec_files": [str(FIXTURES / "alternate.openapi.json")],
                "profiles": {
                    "dev": {"base_url": dev_url, "headers": ["X-POC-Profile: dev"]},
                    "uat": {"base_url": uat_url, "headers": ["X-POC-Profile: uat"]},
                },
            },
            "variables": {
                "base_url": dev_url,
                "spec_files": [str(FIXTURES / "variables.openapi.json")],
                "profiles": {
                    "v1": {"base_url": dev_url, "server_variables": {"version": "v1"}},
                    "v2": {"base_url": dev_url, "server_variables": {"version": "v2"}},
                },
            },
            "data-transfer": {
                "base_url": dev_url,
                "spec_files": [str(FIXTURES / "data-transfer.openapi.json")],
            },
            "errors": {
                "base_url": dev_url,
                "spec_files": [str(FIXTURES / "errors.openapi.json")],
            },
            "security-poc": {
                "base_url": dev_url,
                "spec_files": [str(FIXTURES / "security.openapi.json")],
                "profiles": {
                    "dev": {"base_url": dev_url, "auth": api_key("X-POC-Token", "dev-synthetic-token")},
                    "missing": {"base_url": dev_url},
                },
            },
            "remote-helper": {
                "base_url": dev_url,
                "spec_files": [str(remote_spec_path)],
            },
            "service-a": {
                "base_url": dev_url,
                "spec_files": [str(FIXTURES / "service-a.openapi.json")],
                "profiles": {
                    "dev": {"base_url": dev_url, "auth": api_key("X-Alpha-Token", "alpha-synthetic")},
                    "denied": {"base_url": dev_url, "auth": api_key("X-Alpha-Token", "alpha-denied")},
                },
            },
            "service-b": {
                "base_url": dev_url,
                "spec_files": [str(FIXTURES / "service-b.openapi.json")],
                "profiles": {
                    "dev": {"base_url": dev_url, "auth": api_key("X-Beta-Token", "beta-synthetic")},
                    "denied": {"base_url": dev_url, "auth": api_key("X-Beta-Token", "beta-denied")},
                },
            },
        }
    }
    config_path = GENERATED / "restish.json"
    write_json(config_path, config)
    return config_path


def verify_a01(config, integration_path, frame_path):
    integration = json.loads(integration_path.read_text(encoding="utf-8"))
    frame = json.loads(frame_path.read_text(encoding="utf-8"))
    facts = {
        "integration_original": contract_facts(integration, integration_path),
        "frame_converted": contract_facts(frame, frame_path),
        "frame_original_sha256": sha256(ROOT / "08-knowledge/df/frame-openapi/openapi/swagger.json"),
        "conversion_scope": "仅 POC 临时转换；未修改原始快照，未宣称修正真实网关路由",
    }
    write_json(EVIDENCE / "A01-contract-facts.json", facts)
    checks = []
    for api, required_commands in {
        "df-integration": [
            "page-etl-job", "get-job-detail", "get-task-details", "get-task-detail",
            "export-job", "pre-load-excels",
        ],
        "df-frame": ["数据源", "数据源-1", "数据源-4"],
    }.items():
        completed, stdout, stderr = run_restish(config, f"A01-{api}-help", api, "--help")
        missing = [name for name in required_commands if name not in stdout]
        checks.append(completed.returncode == 0 and not missing)
        facts[f"{api}_missing_required_commands"] = missing
        facts[f"{api}_help_exit_code"] = completed.returncode
        facts[f"{api}_help_stderr"] = stderr
    for name, item in facts.items():
        if isinstance(item, dict) and "unresolved_local_refs" in item:
            checks.append(not item["unresolved_local_refs"])
            checks.append(item["operations"] == item["unique_operation_ids"])
            checks.append(item["missing_operation_ids"] == 0)
    write_json(EVIDENCE / "A01-contract-facts.json", facts)
    add_result(
        "A01", all(checks),
        "Integration 原始契约及 Frame 转换契约可由 Restish 加载，关键命令可发现，本地引用可解析",
        **facts,
    )


def check_requests(test_id, requests, expectations, summary, exit_codes):
    actual = [(item["instance"], item["method"], item["path"]) for item in requests]
    expected = [tuple(item) for item in expectations]
    passed = actual == expected and all(code == 0 for code in exit_codes)
    add_result(test_id, passed, summary, expected=expected, actual=actual,
               exit_codes=exit_codes, requests=requests)


def verify_a02_a05(config):
    servers = []
    try:
        dev_server, dev, dev_thread = start_mock("dev", DEV_PORT)
        uat_server, uat, uat_thread = start_mock("uat", UAT_PORT)
        servers = [(dev_server, dev_thread), (uat_server, uat_thread)]

        start = dev.count()
        exit_codes = []
        for command in ("example", "portal-example", "another-example"):
            completed, _, _ = run_restish(config, f"A02-{command}", "routing", command, "--rsh-no-cache")
            exit_codes.append(completed.returncode)
        requests = dev.since(start)
        check_requests("A02", requests, [
            ("dev", "GET", "/dataintegration/api/v1/example"),
            ("dev", "GET", "/portalService/example"),
            ("dev", "POST", "/userService/example"),
        ], "全局、Path、Operation 级 servers 按覆盖优先级精确路由", exit_codes)

        dev_start, uat_start = dev.count(), uat.count()
        exit_codes = []
        for profile in ("dev", "uat"):
            completed, _, _ = run_restish(config, f"A03-alternate-{profile}", "--rsh-profile", profile,
                                          "alternate", "alternate-ping", "--rsh-no-cache")
            exit_codes.append(completed.returncode)
        for profile in ("v1", "v2"):
            completed, _, _ = run_restish(config, f"A03-variables-{profile}", "--rsh-profile", profile,
                                          "variables", "variable-ping", "--rsh-no-cache")
            exit_codes.append(completed.returncode)
        requests = sorted(dev.since(dev_start) + uat.since(uat_start), key=lambda item: item["observed_at_ns"])
        actual = [(item["instance"], item["path"]) for item in requests]
        expected = [
            ("dev", "/dev-gateway/ping"), ("uat", "/uat-gateway/ping"),
            ("dev", "/gateway/v1/ping"), ("dev", "/gateway/v2/ping"),
        ]
        add_result("A03", actual == expected and len(requests) == 4 and all(code == 0 for code in exit_codes),
                   "Profile 显式选择替代 server，server variables 正确展开，未请求未选环境",
                   expected=expected, actual=actual, exit_codes=exit_codes, requests=requests)

        dev_start, uat_start = dev.count(), uat.count()
        exit_codes = []
        for index, profile in enumerate(("dev", "uat", "dev")):
            completed, _, _ = run_restish(config, f"A04-{index}-{profile}", "--rsh-profile", profile,
                                          "alternate", "alternate-ping", "--rsh-no-cache")
            exit_codes.append(completed.returncode)
        requests = sorted(dev.since(dev_start) + uat.since(uat_start), key=lambda item: item["observed_at_ns"])
        actual = [
            (item["instance"], item["path"], item["headers"].get("x-poc-profile"))
            for item in requests
        ]
        expected = [
            ("dev", "/dev-gateway/ping", "dev"),
            ("uat", "/uat-gateway/ping", "uat"),
            ("dev", "/dev-gateway/ping", "dev"),
        ]
        add_result("A04", actual == expected and all(code == 0 for code in exit_codes),
                   "DEV/UAT/DEV 交替调用共享契约，目标实例和合成认证上下文标记均不串用",
                   contract_sha256=sha256(FIXTURES / "alternate.openapi.json"),
                   expected=expected, actual=actual, exit_codes=exit_codes, requests=requests)

        with tempfile.TemporaryDirectory(prefix="restish-a05-") as clean:
            clean_path = Path(clean)
            other_cwd = clean_path / "other-working-directory"
            home = clean_path / "empty-home"
            cache = clean_path / "empty-cache"
            other_cwd.mkdir()
            home.mkdir()
            cache.mkdir()
            clean_env = os.environ.copy()
            clean_env.pop("RSH_CONFIG", None)
            clean_env.pop("RSH_PROFILE", None)
            clean_env.update({
                "HOME": str(home), "USERPROFILE": str(home), "XDG_CACHE_HOME": str(cache),
                "LOCALAPPDATA": str(clean_path / "local-app-data"),
                "APPDATA": str(clean_path / "app-data"), "NO_COLOR": "1",
            })
            help_result, _, _ = run_restish(
                config, "A05-clean-help", "routing", "--help", cwd=other_cwd, env=clean_env
            )
            dev_start, uat_start = dev.count(), uat.count()
            call_result, _, _ = run_restish(
                config, "A05-clean-call", "--rsh-profile", "dev", "alternate",
                "alternate-ping", "--rsh-no-cache", cwd=other_cwd, env=clean_env
            )
            requests = sorted(dev.since(dev_start) + uat.since(uat_start), key=lambda item: item["observed_at_ns"])
            actual = [(item["instance"], item["path"], item["headers"].get("x-poc-profile"))
                      for item in requests]
            local_passed = (
                help_result.returncode == 0 and call_result.returncode == 0
                and actual == [("dev", "/dev-gateway/ping", "dev")]
            )
            system_name = platform.system()
            current_test_id = "A05-Linux" if system_name == "Linux" else f"A05-{system_name}"
            add_result(current_test_id, local_passed,
                       f"{system_name} 空用户目录、空缓存、不同工作目录下显式配置可完成 Help/调用，无交互阻塞",
                       actual=actual, requests=requests, cwd=str(other_cwd))
            if system_name != "Linux":
                RESULTS.append({
                    "id": "A05-Linux", "status": "BLOCKED",
                    "summary": "本次未执行 Linux 验证，需在 Linux 上复跑同一脚本",
                })
                print("A05-Linux BLOCKED: 当前仅验证 " + system_name)
    finally:
        for server, thread in servers:
            server.shutdown()
            server.server_close()
            thread.join(timeout=5)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--suite", choices=("all", "a01", "a02-a05"), default="all")
    args = parser.parse_args()
    GENERATED.mkdir(parents=True, exist_ok=True)
    EVIDENCE.mkdir(parents=True, exist_ok=True)

    integration_path = ROOT / "08-knowledge/df/integration-openapi/openapi/openapi.json"
    frame_source_path = ROOT / "08-knowledge/df/frame-openapi/openapi/swagger.json"
    frame_source = json.loads(frame_source_path.read_text(encoding="utf-8"))
    frame_path = GENERATED / "frame-openapi-3.json"
    write_json(frame_path, convert(frame_source))
    config = create_config(frame_path)

    if args.suite in {"all", "a01"}:
        verify_a01(config, integration_path, frame_path)
    if args.suite in {"all", "a02-a05"}:
        verify_a02_a05(config)

    report = {
        "started_context": "2026-12-12 OpenAPI CLI POC A01-A05",
        "recorded_at": datetime.now(timezone.utc).isoformat(),
        "restish_version": subprocess.run(
            [os.environ.get("RESTISH_BIN") or shutil.which("restish"), "--version"],
            capture_output=True, text=True, check=False,
        ).stdout.strip(),
        "os": platform.platform(),
        "python": sys.version,
        "shell": "由调用 Shell 启动；子进程无 TTY、stdin=DEVNULL",
        "config": str(config),
        "results": RESULTS,
    }
    write_json(EVIDENCE / f"results-{args.suite}.json", report)
    failed = [item["id"] for item in RESULTS if item["status"] == "FAIL"]
    print(f"证据目录: {EVIDENCE}")
    if failed:
        print("失败项: " + ", ".join(failed))
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
