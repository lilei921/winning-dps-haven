"""B06 写入前闸门：重新读取并确认完整 Job 与 B05 基线一致。"""

from datetime import datetime, timezone
import json
from pathlib import Path


PRIVATE = Path(__file__).resolve().parents[1] / "private"
EVIDENCE = PRIVATE / "evidence"
JOB_ID = "542323719725056"
ORG_ID = "490029647110144"


def strict_equal(left, right):
    if type(left) is not type(right):
        return False
    if isinstance(left, dict):
        return left.keys() == right.keys() and all(strict_equal(left[key], right[key]) for key in left)
    if isinstance(left, list):
        return len(left) == len(right) and all(strict_equal(a, b) for a, b in zip(left, right))
    return left == right


def main():
    job_response = json.loads((EVIDENCE / "B06-pre-job-detail.stdout.bin").read_bytes())
    tasks_response = json.loads((EVIDENCE / "B06-pre-task-details.stdout.bin").read_bytes())
    assert job_response.get("success") is True and tasks_response.get("success") is True
    job = job_response["data"]
    tasks = tasks_response["data"]
    assert job["id"] == JOB_ID and job["orgId"] == ORG_ID and job["releaseState"] == "OFFLINE"
    assert {item["id"] for item in job.get("tasks", [])} == {item["id"] for item in tasks}
    assert all(item["jobId"] == JOB_ID and item["orgId"] == ORG_ID for item in tasks)
    job["tasks"] = tasks
    baseline = json.loads((PRIVATE / "job-before.json").read_text(encoding="utf-8"))
    if not strict_equal(job, baseline):
        raise RuntimeError("B06 前当前 Job 与 B05 基线不一致；停止写入")

    run_id = "restish-poc-" + datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%SZ")
    edit = json.loads(json.dumps(job, ensure_ascii=False))
    edit["remark"] = run_id
    (PRIVATE / "job-current.json").write_text(json.dumps(job, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    (PRIVATE / "job-edit.json").write_text(json.dumps(edit, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    metadata = {"runId": run_id, "originalJobRemark": job.get("remark"), "precondition": "current DTO equals B05 baseline"}
    (PRIVATE / "run.json").write_text(json.dumps(metadata, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"B06 前置校验通过；仅顶层 remark 将改为 {run_id}，其他字段保持当前完整 DTO。")


if __name__ == "__main__":
    main()
