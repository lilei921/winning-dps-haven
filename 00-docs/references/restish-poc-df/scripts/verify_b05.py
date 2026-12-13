"""B05：校验真实 DTO，并通过本机 Mock 比较 Restish @file 请求体。

真实报文仅发送到 127.0.0.1 临时端口；本脚本不会访问 DEV 或执行写接口。
"""

from decimal import Decimal
import hashlib
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
import json
from pathlib import Path
import subprocess
import threading


PRIVATE = Path(__file__).resolve().parents[1] / "private"
EVIDENCE = PRIVATE / "evidence"
SAFE_INTEGER = 9007199254740991


def load_json(data):
    """整数保持 Python int，精确小数使用 Decimal，避免二进制浮点先行损精度。"""
    return json.loads(data, parse_float=Decimal)


def strict_equal(left, right):
    """递归严格比较 JSON 类型和值，特别禁止 bool 与 int 等价。"""
    if type(left) is not type(right):
        return False
    if isinstance(left, dict):
        return left.keys() == right.keys() and all(strict_equal(left[key], right[key]) for key in left)
    if isinstance(left, list):
        return len(left) == len(right) and all(strict_equal(a, b) for a, b in zip(left, right))
    return left == right


def inspect_numbers(value, path="$", findings=None):
    if findings is None:
        findings = {"unsafeIntegers": [], "decimals": []}
    if isinstance(value, bool):
        return findings
    if isinstance(value, int) and abs(value) > SAFE_INTEGER:
        findings["unsafeIntegers"].append({"path": path, "value": str(value)})
    elif isinstance(value, Decimal):
        findings["decimals"].append({"path": path, "value": str(value)})
    elif isinstance(value, dict):
        for key, item in value.items():
            inspect_numbers(item, f"{path}.{key}", findings)
    elif isinstance(value, list):
        for index, item in enumerate(value):
            inspect_numbers(item, f"{path}[{index}]", findings)
    return findings


class CaptureHandler(BaseHTTPRequestHandler):
    def do_POST(self):
        length = int(self.headers.get("Content-Length", "0"))
        body = self.rfile.read(length)
        self.server.captured.append({"path": self.path, "body": body})
        payload = b'{"success":true,"data":{}}'
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(payload)))
        self.end_headers()
        self.wfile.write(payload)

    def log_message(self, *args):
        pass


def main():
    response = load_json((EVIDENCE / "B05-get-task-detail.stdout.bin").read_bytes())
    task = response.get("data")
    assert response.get("success") is True and isinstance(task, dict)
    assert task.get("id") == "542323724328960"
    assert task.get("jobId") == "542323719725056"
    assert task.get("orgId") == "490029647110144"
    assert task.get("taskType") == "DF"
    assert isinstance(task.get("stepList"), list) and task["stepList"]
    assert isinstance(task.get("hopList"), list)
    assert all(isinstance(task.get(key), str) and task[key] for key in (
        "sourceDatasourceId", "targetDatasourceId", "tableId", "tableName",
    ))
    step_ids = {step["id"] for step in task["stepList"]}
    assert all(step.get("taskId") == task["id"] and step.get("jobId") == task["jobId"] for step in task["stepList"])
    assert all(hop.get("fromStepId") in step_ids and hop.get("toStepId") in step_ids for hop in task["hopList"])
    assert any(step.get("columns") or step.get("mappings") for step in task["stepList"])

    task_path = PRIVATE / "task-before.json"
    task_path.write_text(json.dumps(task, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    payloads = {
        "job": (PRIVATE / "job-before.json").read_bytes(),
        "task": task_path.read_bytes(),
    }
    findings = {name: inspect_numbers(load_json(data)) for name, data in payloads.items()}
    risky = any(item["unsafeIntegers"] or item["decimals"] for item in findings.values())
    if risky:
        raise RuntimeError("发现需人工判定的裸大整数或精确小数；停止 B05 Mock 和后续写入")

    server = ThreadingHTTPServer(("127.0.0.1", 0), CaptureHandler)
    server.captured = []
    thread = threading.Thread(target=server.serve_forever, daemon=True)
    thread.start()
    comparisons = []
    try:
        config = {
            "apis": {
                "df-integration": {
                    "base_url": f"http://127.0.0.1:{server.server_port}",
                    "spec_files": [str(PRIVATE / "integration-poc.openapi.json")],
                    "profiles": {"dev": {"base_url": f"http://127.0.0.1:{server.server_port}"}},
                }
            }
        }
        config_path = PRIVATE / "mock-config.json"
        config_path.write_text(json.dumps(config, indent=2) + "\n", encoding="utf-8")
        for name, operation, filename in (
            ("job", "get-job-detail", "job-before.json"),
            ("task", "get-task-detail", "task-before.json"),
        ):
            command = [
                "restish", "--rsh-config", str(config_path), "--rsh-profile", "dev",
                "df-integration", operation, f"@./{filename}", "--rsh-retry", "0", "--rsh-no-cache",
            ]
            completed = subprocess.run(
                command, cwd=PRIVATE, stdout=subprocess.PIPE, stderr=subprocess.PIPE, check=False,
            )
            (EVIDENCE / f"B05-mock-{name}.stdout.bin").write_bytes(completed.stdout)
            (EVIDENCE / f"B05-mock-{name}.stderr.bin").write_bytes(completed.stderr)
            if completed.returncode != 0:
                raise RuntimeError(f"Restish 本地 Mock 调用失败：{name}")
    finally:
        server.shutdown()
        server.server_close()
        thread.join()

    if len(server.captured) != 2:
        raise RuntimeError(f"Mock 请求数量异常：{len(server.captured)}")
    for name, captured in zip(("job", "task"), server.captured):
        source = load_json(payloads[name])
        actual = load_json(captured["body"])
        # 原始捕获仅保存在私有目录，不打印真实业务内容。
        (EVIDENCE / f"B05-mock-{name}-request.json").write_bytes(captured["body"])
        comparisons.append({
            "name": name,
            "path": captured["path"],
            "inputSha256": hashlib.sha256(payloads[name]).hexdigest(),
            "wireSha256": hashlib.sha256(captured["body"]).hexdigest(),
            "strictSemanticEqual": strict_equal(source, actual),
            "bytesEqual": payloads[name] == captured["body"],
        })
    passed = all(item["strictSemanticEqual"] for item in comparisons)
    report = {
        "status": "PASS" if passed else "FAIL",
        "task": {"id": task["id"], "jobId": task["jobId"], "orgId": task["orgId"]},
        "stepCount": len(task["stepList"]),
        "hopCount": len(task["hopList"]),
        "numericFindings": findings,
        "comparisons": comparisons,
        "note": "普通格式化不要求字节一致；A06 合成裸 int64 的既有 FAIL 不由本项改写。",
    }
    (EVIDENCE / "B05-result.json").write_text(
        json.dumps(report, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    print(json.dumps(report, ensure_ascii=False, indent=2))
    if not passed:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
