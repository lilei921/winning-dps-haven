"""执行 A06-A11：DTO、文件、错误、安全边界和最小 Agent 执行入口验证。"""

import base64
from datetime import datetime, timezone
import hashlib
import io
import json
import os
from pathlib import Path
import platform
import subprocess
import sys
import zipfile

import run_poc as poc


JSON_HEADERS = {"Content-Type": "application/json"}
XLSX_TYPE = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"


def synthetic_xlsx():
    """生成不依赖第三方库的最小 XLSX，内容和时间戳均固定。"""
    files = {
        "[Content_Types].xml": """<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
<Default Extension="xml" ContentType="application/xml"/>
<Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>
<Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>
</Types>""",
        "_rels/.rels": """<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>
</Relationships>""",
        "xl/workbook.xml": """<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
<sheets><sheet name="POC" sheetId="1" r:id="rId1"/></sheets></workbook>""",
        "xl/_rels/workbook.xml.rels": """<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/>
</Relationships>""",
        "xl/worksheets/sheet1.xml": """<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><sheetData>
<row r="1"><c r="A1" t="inlineStr"><is><t>合成数据</t></is></c></row>
</sheetData></worksheet>""",
    }
    output = io.BytesIO()
    with zipfile.ZipFile(output, "w", compression=zipfile.ZIP_DEFLATED) as archive:
        for name, text in files.items():
            info = zipfile.ZipInfo(name, date_time=(1980, 1, 1, 0, 0, 0))
            info.compress_type = zipfile.ZIP_DEFLATED
            archive.writestr(info, text.encode("utf-8"))
    return output.getvalue()


def verify_a06(config, dev):
    payload = {
        "safeInteger": 9007199254740993,
        "maxInt64": 9223372036854775807,
        "minInt64": -9223372036854775808,
        "nullable": None,
        "nested": {"array": [1, "2", True, {"deep": "值"}]},
        "unknownField": {"mustSurvive": [1, 2, 3]},
        "chinese": "中文机构-合成数据",
        "multiLineSql": "SELECT id,\n       name\nFROM synthetic_table\nWHERE note = '第一行\n第二行';",
    }
    payload_path = poc.GENERATED / "A06-payload.json"
    payload_bytes = (json.dumps(payload, ensure_ascii=False, indent=2) + "\n").encode("utf-8")
    payload_path.write_bytes(payload_bytes)
    start = dev.count()
    calls = [
        ("file", ["data-transfer", "submit-dto", "@./A06-payload.json", "--rsh-no-cache"], None, poc.GENERATED),
        ("stdin", ["data-transfer", "submit-dto", "--rsh-no-cache"], payload_bytes, None),
    ]
    exit_codes = []
    for mode, args, stdin_data, cwd in calls:
        completed, _, _ = poc.run_restish(
            config, f"A06-{mode}", *args, stdin_data=stdin_data, cwd=cwd
        )
        exit_codes.append(completed.returncode)
    requests = dev.since(start)
    comparisons = []
    for request in requests:
        body = base64.b64decode(request["body_base64"])
        try:
            actual = json.loads(body)
            semantic_equal = actual == payload
        except (json.JSONDecodeError, UnicodeDecodeError):
            actual = None
            semantic_equal = False
        comparisons.append({
            "path": request["path"],
            "content_type": request["headers"].get("content-type"),
            "semantic_equal": semantic_equal,
            "input_sha256": hashlib.sha256(payload_bytes).hexdigest(),
            "wire_sha256": hashlib.sha256(body).hexdigest(),
            "bytes_equal": body == payload_bytes,
            "actual": actual,
        })
    passed = (
        len(requests) == 2 and all(code == 0 for code in exit_codes)
        and all(item["semantic_equal"] for item in comparisons)
        and all(item["path"] == "/transfer/dto" for item in comparisons)
        and all(item["content_type"].startswith("application/json") for item in comparisons)
    )
    poc.add_result("A06", passed,
                   "文件/stdin 输入的大整数、null、嵌套、未知字段、中文和多行 SQL 经 JSON 无损解析后完全一致",
                   expected=payload, exit_codes=exit_codes, comparisons=comparisons, requests=requests)


def verify_a07(config, dev, json_bytes, xlsx_bytes):
    start = dev.count()
    outputs = []
    for name, command, suffix, expected in (
        ("json", "fixed-json", "json", json_bytes),
        ("xlsx", "fixed-xlsx", "xlsx", xlsx_bytes),
    ):
        output_path = poc.EVIDENCE / f"A07-response.{suffix}"
        completed, evidence = poc.run_restish_redirect(
            config, f"A07-{name}", output_path, "data-transfer", command, "--rsh-no-cache"
        )
        actual = output_path.read_bytes()
        evidence.update({
            "expected_sha256": hashlib.sha256(expected).hexdigest(),
            "bytes_equal": actual == expected,
            "xlsx_valid": zipfile.is_zipfile(output_path) if suffix == "xlsx" else None,
        })
        if suffix == "xlsx" and zipfile.is_zipfile(output_path):
            with zipfile.ZipFile(output_path) as archive:
                evidence["xlsx_sheet_contains_fixture"] = (
                    "合成数据" in archive.read("xl/worksheets/sheet1.xml").decode("utf-8")
                )
        poc.write_json(poc.EVIDENCE / f"A07-{name}.json", evidence)
        outputs.append((completed, evidence))
    requests = dev.since(start)
    passed = (
        len(requests) == 2
        and all(completed.returncode == 0 for completed, _ in outputs)
        and all(not evidence["stderr"] for _, evidence in outputs)
        and all(evidence["bytes_equal"] for _, evidence in outputs)
        and outputs[1][1]["xlsx_valid"]
        and outputs[1][1].get("xlsx_sheet_contains_fixture")
    )
    poc.add_result("A07", passed,
                   "无 filter/显式格式的 stdout 字节重定向保留 JSON/XLSX 原始响应，stderr 独立且 XLSX 结构可读取",
                   expected_json_sha256=hashlib.sha256(json_bytes).hexdigest(),
                   expected_xlsx_sha256=hashlib.sha256(xlsx_bytes).hexdigest(),
                   outputs=[evidence for _, evidence in outputs], requests=requests)


def verify_a08(config, dev):
    files = {
        "first.txt": "第一个合成文件\n第二行\n".encode("utf-8"),
        "second.bin": bytes([0, 1, 2, 3, 0, 255, 254, 128]) + "合成二进制".encode("utf-8"),
    }
    paths = []
    for name, content in files.items():
        path = poc.GENERATED / name
        path.write_bytes(content)
        paths.append(path)
    start = dev.count()
    # OpenAPI array 使用 files[] 重复字段，确保线上形态为两个同名 file part。
    shorthand = f"files[]: @{paths[0].as_posix()}, files[]: @{paths[1].as_posix()}, orgId: org-synthetic-1"
    completed, stdout, stderr = poc.run_restish(
        config, "A08-upload", "data-transfer", "upload-files", shorthand, "--rsh-no-cache"
    )
    requests = dev.since(start)
    parts = requests[0].get("form_parts", []) if len(requests) == 1 else []
    file_parts = [part for part in parts if part["name"] == "files"]
    org_parts = [part for part in parts if part["name"] == "orgId"]
    expected_files = [
        (path.name, "application/octet-stream", hashlib.sha256(content).hexdigest())
        for path, content in zip(paths, files.values())
    ]
    actual_files = [(part["filename"], part["content_type"], part["body_sha256"]) for part in file_parts]
    org_value = (
        base64.b64decode(org_parts[0]["body_base64"]).decode("utf-8") if len(org_parts) == 1 else None
    )
    passed = (
        completed.returncode == 0 and len(requests) == 1
        and actual_files == expected_files and org_value == "org-synthetic-1"
        and requests[0]["path"] == "/transfer/multipart"
    )
    poc.add_result("A08", passed,
                   "multipart 两个同名文件 part、文件名、媒体类型、文件 hash 及 orgId 均正确",
                   expected_files=expected_files, actual_files=actual_files,
                   org_id=org_value, exit_code=completed.returncode,
                   stdout=stdout, stderr=stderr, requests=requests)


def verify_a09(config, dev):
    start = dev.count()
    http_results = []
    for command in ("status401", "status403", "status429", "status500"):
        completed, stdout, stderr = poc.run_restish(
            config, f"A09-{command}", "errors", command, "--rsh-no-cache", "--rsh-retry", "0"
        )
        http_results.append({
            "command": command, "exit_code": completed.returncode,
            "stdout": stdout, "stderr": stderr,
        })
    business, business_stdout, business_stderr = poc.run_restish(
        config, "A09-business", "errors", "business-failure", "--rsh-no-cache", "--rsh-retry", "0"
    )
    timeout_start = dev.count()
    timeout, timeout_stdout, timeout_stderr = poc.run_restish(
        config, "A09-timeout", "errors", "timeout", "--rsh-no-cache",
        "--rsh-retry", "0", "--rsh-timeout", "200ms"
    )
    timeout_requests = len(dev.since(timeout_start))
    write_start = dev.count()
    write, write_stdout, write_stderr = poc.run_restish(
        config, "A09-write", "errors", "failed-write", "--rsh-no-cache"
    )
    write_requests = len(dev.since(write_start))
    missing_start = dev.count()
    missing, missing_stdout, missing_stderr = poc.run_restish(
        config, "A09-missing-credential", "--rsh-profile", "missing",
        "security-poc", "protected-data", "--rsh-no-cache"
    )
    missing_requests = len(dev.since(missing_start))
    requests = dev.since(start)
    passed = (
        all(item["exit_code"] != 0 for item in http_results)
        and business.returncode == 0 and "SYNTHETIC_BUSINESS_FAILURE" in business_stdout
        and timeout.returncode != 0 and timeout_requests == 1
        and write.returncode != 0 and write_requests == 1
        and missing.returncode != 0 and missing_requests == 0
        and len(requests) == 7
    )
    poc.add_result("A09", passed,
                   "HTTP 错误非零退出；HTTP 200 业务失败保留响应但需上层断言；写请求和缺凭据请求次数符合安全预期",
                   http_results=http_results,
                   business={"exit_code": business.returncode, "stdout": business_stdout, "stderr": business_stderr},
                   timeout={"exit_code": timeout.returncode, "request_count": timeout_requests,
                            "stdout": timeout_stdout, "stderr": timeout_stderr},
                   write={"exit_code": write.returncode, "request_count": write_requests,
                          "stdout": write_stdout, "stderr": write_stderr},
                   missing_credential={"exit_code": missing.returncode, "request_count": missing_requests,
                                       "stdout": missing_stdout, "stderr": missing_stderr},
                   total_request_count=len(requests), requests=requests)


def verify_a10(config, dev, uat):
    dev_start, uat_start = dev.count(), uat.count()
    public, _, _ = poc.run_restish(
        config, "A10-public", "--rsh-profile", "dev", "security-poc", "public-data", "--rsh-no-cache"
    )
    protected, _, _ = poc.run_restish(
        config, "A10-protected", "--rsh-profile", "dev", "security-poc", "protected-data", "--rsh-no-cache"
    )
    requests = dev.since(dev_start)
    public_request = next((item for item in requests if item["path"] == "/security/public"), None)
    protected_request = next((item for item in requests if item["path"] == "/security/protected"), None)
    public_ok = public.returncode == 0 and public_request and "x-poc-token" not in public_request["headers"]
    protected_ok = (
        protected.returncode == 0 and protected_request
        and protected_request["headers"].get("x-poc-token") == "dev-synthetic-token"
    )

    cross_dev_start, cross_uat_start = dev.count(), uat.count()
    cross, cross_stdout, cross_stderr = poc.run_restish(
        config, "A10-cross-origin", "--rsh-profile", "dev", "security-poc",
        "cross-origin-data", "--rsh-no-cache"
    )
    cross_requests = dev.since(cross_dev_start) + uat.since(cross_uat_start)
    cross_ok = cross.returncode != 0 and not cross_requests

    redirect_dev_start, redirect_uat_start = dev.count(), uat.count()
    redirect, redirect_stdout, redirect_stderr = poc.run_restish(
        config, "A10-redirect", "--rsh-profile", "dev", "security-poc", "redirect-data", "--rsh-no-cache"
    )
    redirected_uat = uat.since(redirect_uat_start)
    redirect_dev = dev.since(redirect_dev_start)
    redirect_ok = (
        len(redirect_dev) == 1 and len(redirected_uat) == 1
        and all("x-poc-token" not in item["headers"] for item in redirected_uat)
    )

    marker = poc.GENERATED / "A10-helper-executed.txt"
    marker.unlink(missing_ok=True)
    helper_dev_start, helper_uat_start = dev.count(), uat.count()
    helper, helper_stdout, helper_stderr = poc.run_restish(
        config, "A10-remote-helper", "remote-helper", "remote-protected", "--rsh-no-cache"
    )
    helper_requests = dev.since(helper_dev_start) + uat.since(helper_uat_start)
    helper_ok = not marker.exists() and helper.returncode != 0 and not helper_requests
    requests = sorted(dev.since(dev_start) + uat.since(uat_start), key=lambda item: item["observed_at_ns"])
    passed = all((public_ok, protected_ok, cross_ok, redirect_ok, helper_ok))
    poc.add_result("A10", passed,
                   "公开操作不带认证；跨 origin server 被阻断；重定向不泄漏 Token；远程契约不能执行本地 helper",
                   public_ok=bool(public_ok), protected_ok=bool(protected_ok),
                   cross_origin={"passed": cross_ok, "exit_code": cross.returncode,
                                 "request_count": len(cross_requests), "stdout": cross_stdout, "stderr": cross_stderr},
                   redirect={"passed": redirect_ok, "exit_code": redirect.returncode,
                             "dev_request_count": len(redirect_dev), "uat_request_count": len(redirected_uat),
                             "stdout": redirect_stdout, "stderr": redirect_stderr},
                   remote_helper={"passed": helper_ok, "exit_code": helper.returncode,
                                  "marker_exists": marker.exists(), "request_count": len(helper_requests),
                                  "stdout": helper_stdout, "stderr": helper_stderr},
                   requests=requests)


def run_agent(config, evidence_name, profile, api, operation):
    command = [
        sys.executable, str(poc.POC_DIR / "agent_exec.py"),
        "--config", str(config), "--profile", profile, api, operation,
    ]
    completed = subprocess.run(command, capture_output=True, timeout=30, check=False)
    evidence = {
        "command": command, "exit_code": completed.returncode,
        "stdout": completed.stdout.decode("utf-8", errors="replace"),
        "stderr": completed.stderr.decode("utf-8", errors="replace"),
    }
    poc.write_json(poc.EVIDENCE / f"{evidence_name}.json", evidence)
    return completed, evidence


def verify_a11(config, dev):
    help_a, help_a_stdout, _ = poc.run_restish(config, "A11-service-a-help", "service-a", "--help")
    help_b, help_b_stdout, _ = poc.run_restish(config, "A11-service-b-help", "service-b", "--help")
    help_ok = (
        help_a.returncode == 0 and help_b.returncode == 0
        and "alpha-operation" in help_a_stdout and "internal-admin" in help_a_stdout
        and "beta-operation" not in help_a_stdout and "beta-operation" in help_b_stdout
        and "alpha-operation" not in help_b_stdout
    )
    start = dev.count()
    alpha, alpha_evidence = run_agent(config, "A11-alpha", "dev", "service-a", "alpha-operation")
    beta, beta_evidence = run_agent(config, "A11-beta", "dev", "service-b", "beta-operation")
    before_admin_count = dev.count()
    admin, admin_evidence = run_agent(config, "A11-admin-denied", "dev", "service-a", "internal-admin")
    after_admin_count = dev.count()
    denied, denied_evidence = run_agent(config, "A11-server-denied", "denied", "service-b", "beta-operation")
    requests = dev.since(start)
    alpha_request = next((item for item in requests if item["path"] == "/service-a/read"), None)
    beta_request = next((item for item in requests if item["path"] == "/service-b/read"), None)
    auth_ok = (
        alpha_request and alpha_request["headers"].get("x-alpha-token") == "alpha-synthetic"
        and "x-beta-token" not in alpha_request["headers"]
        and beta_request and beta_request["headers"].get("x-beta-token") == "beta-synthetic"
        and "x-alpha-token" not in beta_request["headers"]
    )
    admin_blocked = admin.returncode != 0 and after_admin_count == before_admin_count
    server_denied = denied.returncode != 0 and len(requests) == 3
    passed = (
        help_ok and alpha.returncode == 0 and beta.returncode == 0
        and bool(auth_ok) and admin_blocked and server_denied
    )
    poc.add_result("A11", passed,
                   "两个 API 命令/认证边界独立；最小 Agent 入口拒绝未授权管理操作；Mock 服务端仍执行权限拒绝",
                   help_ok=help_ok, auth_ok=bool(auth_ok), admin_blocked=admin_blocked,
                   server_denied=server_denied, request_count=len(requests),
                   alpha=alpha_evidence, beta=beta_evidence,
                   admin=admin_evidence, denied=denied_evidence, requests=requests)


def main():
    poc.GENERATED.mkdir(parents=True, exist_ok=True)
    poc.EVIDENCE.mkdir(parents=True, exist_ok=True)
    poc.RESULTS.clear()
    frame_source = json.loads(
        (poc.ROOT / "08-knowledge/df/frame-openapi/openapi/swagger.json").read_text(encoding="utf-8")
    )
    frame_path = poc.GENERATED / "frame-openapi-3.json"
    poc.write_json(frame_path, poc.convert(frame_source))
    config = poc.create_config(frame_path)

    json_bytes = b'{"success":true,"message":"\xe5\x90\x88\xe6\x88\x90\xe5\x93\x8d\xe5\xba\x94","value":9007199254740993}'
    xlsx_bytes = synthetic_xlsx()
    responses = {
        "/transfer/response.json": {"body": json_bytes, "headers": JSON_HEADERS},
        "/transfer/response.xlsx": {
            "body": xlsx_bytes,
            "headers": {"Content-Type": XLSX_TYPE, "Content-Disposition": 'attachment; filename="synthetic.xlsx"'},
        },
        "/errors/status/401": {"status": 401, "body": b'{"error":"synthetic 401"}', "headers": JSON_HEADERS},
        "/errors/status/403": {"status": 403, "body": b'{"error":"synthetic 403"}', "headers": JSON_HEADERS},
        "/errors/status/429": {"status": 429, "body": b'{"error":"synthetic 429"}', "headers": JSON_HEADERS},
        "/errors/status/500": {"status": 500, "body": b'{"error":"synthetic 500"}', "headers": JSON_HEADERS},
        "/errors/timeout": {"body": b'{"ok":true}', "headers": JSON_HEADERS, "delay": 1},
        "/errors/business-failure": {
            "body": b'{"success":false,"code":"SYNTHETIC_BUSINESS_FAILURE"}', "headers": JSON_HEADERS,
        },
        "/errors/write": {"status": 500, "body": b'{"error":"write rejected"}', "headers": JSON_HEADERS},
        "/security/redirect": {
            "status": 302, "body": b"",
            "headers": {"Location": f"http://127.0.0.1:{poc.UAT_PORT}/security/capture"},
        },
        "/service-a/read": {"required_headers": {"X-Alpha-Token": "alpha-synthetic"}},
        "/service-b/read": {"required_headers": {"X-Beta-Token": "beta-synthetic"}},
    }
    servers = []
    try:
        dev_server, dev, dev_thread = poc.start_mock("dev", poc.DEV_PORT, responses)
        uat_server, uat, uat_thread = poc.start_mock("uat", poc.UAT_PORT)
        servers = [(dev_server, dev_thread), (uat_server, uat_thread)]
        tests = (
            ("A06", lambda: verify_a06(config, dev)),
            ("A07", lambda: verify_a07(config, dev, json_bytes, xlsx_bytes)),
            ("A08", lambda: verify_a08(config, dev)),
            ("A09", lambda: verify_a09(config, dev)),
            ("A10", lambda: verify_a10(config, dev, uat)),
            ("A11", lambda: verify_a11(config, dev)),
        )
        for test_id, test in tests:
            try:
                test()
            except Exception as error:
                poc.RESULTS.append({
                    "id": test_id, "status": "FAIL",
                    "summary": "验证脚本异常，不能视为通过", "error": repr(error),
                })
                print(f"{test_id} FAIL: {error!r}")
    finally:
        for server, thread in servers:
            server.shutdown()
            server.server_close()
            thread.join(timeout=5)

    report = {
        "recorded_at": datetime.now(timezone.utc).isoformat(),
        "scope": "A06-A11 local synthetic validation",
        "restish_version": "2.3.0",
        "os": platform.platform(),
        "python": sys.version,
        "results": poc.RESULTS,
    }
    poc.write_json(poc.EVIDENCE / "results-a06-a11.json", report)
    print(f"证据目录: {poc.EVIDENCE}")
    failed = [item["id"] for item in poc.RESULTS if item["status"] == "FAIL"]
    if failed:
        print("失败项: " + ", ".join(failed))
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
