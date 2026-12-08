"""G6 交付门禁（P1-16）：manifest + 未关闭高风险 Issue + 已签名审批。

规则：
- 只有 Verified / DrilldownDone 的 Case 可交付；
- 画布必须有 manifest，且哈希校验通过；
- 未关闭的 blocker/high Issue 必须被已签名审批按例外放行（target=delivery 或 exception）；
- 通过后 `CaseService.advance(..., G6=pass)` 进入 Delivered。
"""

from __future__ import annotations

import hashlib
import json
import zipfile
from datetime import datetime
from pathlib import Path
from typing import Any

from app.application.approval_service import ApprovalService
from app.application.assistant import AssistantService
from app.application.case_service import CaseService
from app.domain.case import CaseState, Gate, GateResult
from app.infra.case_store import CaseStore
from app.infra.manifest import verify_manifest, write_manifest
from app.infra.write_guard import WriteGuard

SYSTEM_DIRS = {"operation": "运营决策", "quality": "质量指标", "performance": "绩效考核"}
REPO_ROOT = Path(__file__).resolve().parents[2]
GENERATOR_PATH = REPO_ROOT / "app" / "script_runtime" / "scripts" / "generate_sql_enhanced.py"
DELIVERABLE_STATES = {CaseState.VERIFIED, CaseState.DRILLDOWN_DONE, CaseState.DELIVERED}
BLOCKING_SEVERITIES = {"blocker", "high"}
BLOCKING_STATUSES = {"open", "acknowledged"}


class DeliveryBlocked(RuntimeError):
    def __init__(self, blockers: list[dict[str, Any]]):
        self.blockers = blockers
        super().__init__("交付门禁未通过: " + "; ".join(item.get("code", "") for item in blockers))


class DeliveryService:
    def __init__(self, store: CaseStore, runtime_root: str | Path, *, config_path: str | Path | None = None):
        self.store = store
        self.runtime_root = Path(runtime_root)
        self.case_service = CaseService(store, runtime_root, config_path=config_path)
        self.approvals = ApprovalService(store)

    def canvas_dir(self, case_id: str) -> Path:
        read = self.store.get_case(case_id)
        if not read:
            raise KeyError(case_id)
        return (
            self.runtime_root
            / "env"
            / read["env_key"]
            / "input"
            / SYSTEM_DIRS.get(read["system"], read["system"])
            / read["canvas_dir"]
        )

    def build_manifest(self, case_id: str) -> dict[str, Any]:
        direction = self.canvas_dir(case_id)
        target = write_manifest(direction, case_id=case_id, generator_path=GENERATOR_PATH)
        return {"path": str(target), "problems": verify_manifest(direction)}

    def evaluate(self, case_id: str) -> dict[str, Any]:
        case = self.case_service.ensure(case_id)
        blockers: list[dict[str, Any]] = []
        if case.state not in DELIVERABLE_STATES:
            blockers.append(
                {
                    "code": "CASE_NOT_VERIFIED",
                    "message": f"当前状态 {case.state.value}，需要 Verified / DrilldownDone",
                    "action": "先完成校验（G4）",
                }
            )
        direction = self.canvas_dir(case_id)
        manifest_path = direction / "manifest.json"
        manifest_problems = verify_manifest(direction) if manifest_path.is_file() else ["manifest 不存在"]
        if manifest_problems:
            blockers.append(
                {
                    "code": "MANIFEST_INVALID",
                    "message": "; ".join(manifest_problems[:5]),
                    "action": "重新生成 manifest（POST /api/cases/{id}/manifest）",
                }
            )

        issues = self.store.list_issues(case_id=case_id, status=None)
        unresolved = [
            issue
            for issue in issues
            if issue.get("status") in BLOCKING_STATUSES and issue.get("severity") in BLOCKING_SEVERITIES
        ]
        approvals = self.approvals.list(case_id)
        signed = [item for item in approvals if item.get("decision") == "approved" and item.get("signature_valid")]
        exception = [item for item in signed if item.get("target") in {"delivery", "exception"}]
        if unresolved and not exception:
            blockers.append(
                {
                    "code": "APPROVAL_REQUIRED",
                    "message": f"{len(unresolved)} 个未关闭 blocker/high Issue 缺少已签名例外审批",
                    "action": "创建 target=delivery/exception 的已签名审批",
                    "issues": [issue["issue_id"] for issue in unresolved[:20]],
                }
            )
        return {
            "case_id": case_id,
            "state": case.state.value,
            "ready": not blockers,
            "blockers": blockers,
            "manifest": {
                "path": str(manifest_path),
                "exists": manifest_path.is_file(),
                "problems": manifest_problems,
            },
            "unresolved_high_issues": len(unresolved),
            "signed_exception_approvals": len(exception),
            "package": self.latest_package(case_id),
            "checked_at": datetime.now().isoformat(timespec="seconds"),
        }

    def package(self, case_id: str) -> dict[str, Any]:
        report = self.evaluate(case_id)
        if not report["ready"]:
            raise DeliveryBlocked(report["blockers"])
        direction = self.canvas_dir(case_id)
        read = self.store.get_case(case_id) or {}
        delivery_root = self.runtime_root / "env" / read["env_key"] / "delivery" / case_id
        timestamp = datetime.now().strftime("%Y%m%d-%H%M%S")
        target = delivery_root / timestamp
        target.mkdir(parents=True, exist_ok=True)
        files: list[dict[str, Any]] = []
        for pattern in ("*_指标四层脚本明细.csv", "*_四层脚本汇总.md", "*_生成规则说明.md", "*_交付清单.xlsx", "manifest.json"):
            for path in sorted(direction.glob(pattern)):
                if path.is_file():
                    files.append(
                        {
                            "name": path.name,
                            "path": str(path),
                            "sha256": _sha256(path),
                            "size": path.stat().st_size,
                        }
                    )
        if not files:
            raise DeliveryBlocked([{"code": "NO_ARTIFACTS", "message": "画布没有可交付文件", "action": "先完成生成"}])
        package_manifest = {
            "schema_version": 1,
            "case_id": case_id,
            "generated_at": datetime.now().isoformat(timespec="seconds"),
            "source_dir": str(direction),
            "files": [{key: item[key] for key in ("name", "sha256", "size")} for item in files],
        }
        manifest_path = target / "package_manifest.json"
        doc_path = target / "交付说明.md"
        zip_path = target / "delivery.zip"
        hash_path = target / "delivery.zip.sha256"
        doc = AssistantService(self.store).delivery_doc(case_id)
        doc_path.write_text(doc["markdown"], encoding="utf-8")
        files.append(
            {
                "name": doc_path.name,
                "path": str(doc_path),
                "sha256": _sha256(doc_path),
                "size": doc_path.stat().st_size,
            }
        )
        package_manifest["files"] = [{key: item[key] for key in ("name", "sha256", "size")} for item in files]
        with WriteGuard([delivery_root]).transaction([manifest_path, doc_path, zip_path, hash_path], label="delivery-package"):
            manifest_path.write_text(json.dumps(package_manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
            with zipfile.ZipFile(zip_path, "w", compression=zipfile.ZIP_DEFLATED) as archive:
                for item in files:
                    archive.write(item["path"], arcname=item["name"])
                archive.write(manifest_path, arcname="package_manifest.json")
            digest = _sha256(zip_path)
            hash_path.write_text(f"{digest}  delivery.zip\n", encoding="utf-8")
        return {
            "case_id": case_id,
            "path": str(zip_path),
            "sha256": digest,
            "size": zip_path.stat().st_size,
            "files": [item["name"] for item in files],
            "package_manifest": str(manifest_path),
        }

    def package_file(self, case_id: str) -> Path | None:
        package = self.latest_package(case_id)
        if not package or not package.get("exists"):
            return None
        return Path(package["path"])

    def latest_package(self, case_id: str) -> dict[str, Any] | None:
        read = self.store.get_case(case_id) or {}
        if not read:
            return None
        delivery_root = self.runtime_root / "env" / read["env_key"] / "delivery" / case_id
        candidates = sorted(delivery_root.glob("*/package_manifest.json")) if delivery_root.is_dir() else []
        if not candidates:
            return None
        manifest_path = candidates[-1]
        try:
            manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
        except (OSError, ValueError):
            return None
        zip_path = manifest_path.parent / "delivery.zip"
        return {
            "path": str(zip_path),
            "exists": zip_path.is_file(),
            "sha256": _sha256(zip_path) if zip_path.is_file() else "",
            "generated_at": manifest.get("generated_at") or "",
            "files": [item.get("name") for item in manifest.get("files", [])],
        }

    def deliver(self, case_id: str) -> dict[str, Any]:
        report = self.evaluate(case_id)
        if not report["ready"]:
            raise DeliveryBlocked(report["blockers"])
        case = self.case_service.advance(
            case_id,
            CaseState.DELIVERED,
            gate_result=GateResult(Gate.G6, "pass", (), datetime.now().isoformat(timespec="seconds")),
            reason="G6 交付门禁通过",
        )
        return {"case": case.to_dict(), "report": report}


def _sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()
