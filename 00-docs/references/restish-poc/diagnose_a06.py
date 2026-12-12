"""隔离 A06：区分磁盘 JSON、Python Mock、Restish @file 与 stdin 的责任边界。"""

import base64
from datetime import datetime, timezone
import http.client
import json
import shutil
import subprocess

import run_poc as poc


PAYLOAD = {
    "safeInteger": 9007199254740993,
    "maxInt64": 9223372036854775807,
    "minInt64": -9223372036854775808,
    "nullable": None,
    "nested": {"array": [1, "2", True, {"deep": "值"}]},
    "unknownField": {"mustSurvive": [1, 2, 3]},
    "chinese": "中文机构-合成数据",
    "multiLineSql": "SELECT id,\n       name\nFROM synthetic_table\nWHERE note = '第一行\n第二行';",
}


def decode_request(request):
    body = base64.b64decode(request["body_base64"])
    try:
        parsed = json.loads(body)
    except (json.JSONDecodeError, UnicodeDecodeError) as error:
        return {"semantic_equal": False, "parse_error": repr(error), "raw_body": repr(body)}
    return {
        "semantic_equal": parsed == PAYLOAD,
        "actual_numbers": {key: parsed.get(key) for key in ("safeInteger", "maxInt64", "minInt64")},
        "actual": parsed,
    }


def main():
    poc.GENERATED.mkdir(parents=True, exist_ok=True)
    poc.EVIDENCE.mkdir(parents=True, exist_ok=True)
    payload_path = poc.GENERATED / "A06-diagnostic-payload.json"
    payload_bytes = (json.dumps(PAYLOAD, ensure_ascii=False, indent=2) + "\n").encode("utf-8")
    payload_path.write_bytes(payload_bytes)
    disk_check = json.loads(payload_path.read_bytes()) == PAYLOAD

    frame_path = poc.GENERATED / "frame-openapi-3.json"
    if not frame_path.exists():
        source = json.loads(
            (poc.ROOT / "08-knowledge/df/frame-openapi/openapi/swagger.json").read_text(encoding="utf-8")
        )
        poc.write_json(frame_path, poc.convert(source))
    config = poc.create_config(frame_path)
    results = []
    server = None
    thread = None
    try:
        server, state, thread = poc.start_mock("a06-diagnostic", poc.DEV_PORT)

        def record(name, completed, request):
            result = {
                "case": name,
                "exit_code": completed.returncode,
                "request_count": 1 if request else 0,
                **(decode_request(request) if request else {}),
            }
            results.append(result)
            print(f"{name}: exit={completed.returncode}, semantic_equal={result.get('semantic_equal')}, "
                  f"numbers={result.get('actual_numbers')}")

        restish_cases = (
            ("restish-generated-file", ["data-transfer", "submit-dto", "@./A06-diagnostic-payload.json",
                                        "--rsh-no-cache"], None),
            ("restish-generated-file-explicit-json", ["data-transfer", "submit-dto",
                                                       "@./A06-diagnostic-payload.json", "--rsh-no-cache",
                                                       "--rsh-content-type", "application/json"], None),
            ("restish-generated-stdin", ["data-transfer", "submit-dto", "--rsh-no-cache"], payload_bytes),
            ("restish-generic-file", ["post", f"http://127.0.0.1:{poc.DEV_PORT}/transfer/dto",
                                       "@./A06-diagnostic-payload.json", "--rsh-no-cache"], None),
            ("restish-generic-stdin", ["post", f"http://127.0.0.1:{poc.DEV_PORT}/transfer/dto",
                                        "--rsh-no-cache"], payload_bytes),
        )
        for name, args, stdin_data in restish_cases:
            start = state.count()
            completed, _, _ = poc.run_restish(
                config, f"A06-diagnostic-{name}", *args,
                cwd=poc.GENERATED, stdin_data=stdin_data
            )
            requests = state.since(start)
            record(name, completed, requests[-1] if requests else None)

        curl = shutil.which("curl")
        if curl:
            start = state.count()
            completed = subprocess.run([
                curl, "-sS", "-X", "POST", "-H", "Content-Type: application/json",
                "--data-binary", f"@{payload_path}", f"http://127.0.0.1:{poc.DEV_PORT}/transfer/dto",
            ], capture_output=True, timeout=30, check=False)
            requests = state.since(start)
            record("curl-raw-file", completed, requests[-1] if requests else None)

        start = state.count()
        connection = http.client.HTTPConnection("127.0.0.1", poc.DEV_PORT, timeout=30)
        try:
            connection.request("POST", "/transfer/dto", body=payload_bytes,
                               headers={"Content-Type": "application/json"})
            response = connection.getresponse()
            response.read()
            completed = subprocess.CompletedProcess("python-http.client", response.status - 200)
        finally:
            connection.close()
        requests = state.since(start)
        record("python-raw-bytes", completed, requests[-1] if requests else None)
    finally:
        if server:
            server.shutdown()
            server.server_close()
        if thread:
            thread.join(timeout=5)

    by_name = {item["case"]: item for item in results}
    file_failed = not by_name["restish-generated-file"]["semantic_equal"]
    controls_passed = all(
        by_name[name]["semantic_equal"]
        for name in ("restish-generated-stdin", "restish-generic-stdin", "python-raw-bytes")
    )
    if "curl-raw-file" in by_name:
        controls_passed = controls_passed and by_name["curl-raw-file"]["semantic_equal"]
    conclusion = {
        "disk_json_exact": disk_check,
        "restish_file_failed": file_failed,
        "independent_controls_passed": controls_passed,
        "root_cause": (
            "Restish @file structured-body parsing; not Python JSON generation, Mock parsing, stdin, or raw HTTP transport"
            if disk_check and file_failed and controls_passed else "需要根据逐项结果继续定位"
        ),
    }
    report = {
        "recorded_at": datetime.now(timezone.utc).isoformat(),
        "payload_sha256": poc.sha256(payload_path),
        "expected_numbers": {key: PAYLOAD[key] for key in ("safeInteger", "maxInt64", "minInt64")},
        "results": results,
        "conclusion": conclusion,
    }
    poc.write_json(poc.EVIDENCE / "A06-diagnosis.json", report)
    print(json.dumps(conclusion, ensure_ascii=False, indent=2))
    return 0 if disk_check and file_failed and controls_passed else 1


if __name__ == "__main__":
    raise SystemExit(main())
