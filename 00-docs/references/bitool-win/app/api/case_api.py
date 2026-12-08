"""P0 只读 Case/Issue API。

只读索引端点，不修改业务文件；`/api/index/rebuild` 只重建 SQLite 索引。
"""

from __future__ import annotations

import csv
import io
import json
from http import HTTPStatus
from pathlib import Path
from urllib.parse import parse_qs, unquote

from app.infra.case_store import CaseStore
from app.application.approval_service import ApprovalService, ApprovalServiceError
from app.application.assistant import AssistantService
from app.application.case_service import CaseService
from app.application.delivery_service import DeliveryBlocked, DeliveryService
from app.application.hospital_profile import HospitalProfile
from app.application.profile_audit import ProfileAuditor
from app.application.issue_service import IssueService, IssueServiceError
from app.application.readiness_service import ReadinessService
from app.application.reconcile_service import ReconcileService
from app.infra.file_indexer import CaseFileIndexer


def _query_one(parsed, name: str, default: str = "") -> str:
    values = parse_qs(parsed.query).get(name) or [default]
    return str(values[0] or default).strip()


def _query_list(parsed, name: str) -> list[str]:
    return [str(item).strip() for item in parse_qs(parsed.query).get(name, []) if str(item).strip()]


def _store(db_path: str | Path) -> CaseStore:
    return CaseStore(db_path)


def _indexed(db_path: Path) -> bool:
    return db_path.is_file()


def handle_cases_export(handler, parsed, db_path: Path):
    query = parse_qs(parsed.query)
    env_key = (query.get("env") or [""])[0]
    state = (query.get("state") or [""])[0]
    if not Path(db_path).is_file():
        return handler.send_json({"error": "索引尚未建立"}, status=HTTPStatus.NOT_FOUND)
    store = CaseStore(db_path)
    cases = store.list_cases(env_key=env_key, state=state, limit=1000)
    rows = []
    for case in cases:
        issues = store.list_issues(case_id=case["case_id"], status=None)
        active = [item for item in issues if item.get("status") in {"open", "acknowledged"}]
        rows.append(
            [
                case["case_id"],
                case.get("env_key", ""),
                case.get("system", ""),
                case.get("canvas_dir", ""),
                case.get("state", ""),
                case.get("indicator_count", 0),
                len(active),
                sum(1 for item in active if item.get("severity") == "blocker"),
                sum(1 for item in active if item.get("severity") == "high"),
            ]
        )
    output = io.StringIO()
    writer = csv.writer(output)
    writer.writerow(["case_id", "env_key", "system", "canvas_dir", "state", "indicator_count", "open_issues", "blockers", "high_issues"])
    writer.writerows(rows)
    body = ("\ufeff" + output.getvalue()).encode("utf-8")
    handler.send_response(HTTPStatus.OK)
    handler.send_header("Content-Type", "text/csv; charset=utf-8")
    handler.send_header("Content-Disposition", 'attachment; filename="cases.csv"')
    handler.send_header("Content-Length", str(len(body)))
    handler.send_header("Cache-Control", "no-store")
    handler.end_headers()
    handler.wfile.write(body)
    return None


def handle_case_get(handler, parsed, db_path: Path, runtime_root: Path, config_path: Path):
    path = parsed.path.rstrip("/") or "/"
    store = _store(db_path)
    indexed = _indexed(db_path)
    if path == "/api/cases/summary":
        summary = store.summary(env_key=_query_one(parsed, "env") or None) if indexed else {"cases": 0, "open_issues": 0, "by_state": {}, "by_cause": {}}
        return handler.send_json({"data": summary, "indexed": indexed, "db": str(db_path)})
    if path == "/api/cases":
        if not indexed:
            return handler.send_json({"data": [], "indexed": False, "db": str(db_path)})
        limit = _int_param(parsed, "limit", 200, minimum=1, maximum=1000)
        offset = _int_param(parsed, "offset", 0, minimum=0, maximum=100000)
        rows = store.list_cases(
            env_key=_query_one(parsed, "env") or None,
            system=_query_one(parsed, "system") or None,
            state=_query_one(parsed, "state") or None,
            query=_query_one(parsed, "q") or None,
            limit=limit,
            offset=offset,
        )
        return handler.send_json(
            {
                "data": rows,
                "indexed": True,
                "limit": limit,
                "offset": offset,
                "summary": store.summary(env_key=_query_one(parsed, "env") or None),
                "db": str(db_path),
            }
        )
    if path == "/api/cases/reconcile":
        env_key = _query_one(parsed, "env")
        if not env_key:
            return handler.send_json({"error": "需要 env 参数"}, status=HTTPStatus.BAD_REQUEST)
        if not _indexed(db_path):
            return handler.send_json({"error": "索引尚未建立", "indexed": False}, status=HTTPStatus.NOT_FOUND)
        report = ReconcileService(store, runtime_root, config_path=config_path).reconcile(env_key)
        return handler.send_json({"data": report, "indexed": True})

    case_id = unquote(path[len("/api/cases/") :])
    if case_id.endswith("/profile-audit"):
        audit_case_id = case_id[: -len("/profile-audit")]
        if not store.get_case(audit_case_id):
            return handler.send_json({"error": f"Case 不存在: {audit_case_id}"}, status=HTTPStatus.NOT_FOUND)
        profile = HospitalProfile.load_near(config_path)
        result = ProfileAuditor(store, runtime_root, profile).audit(audit_case_id)
        return handler.send_json({"data": result, "indexed": True})
    if case_id.endswith("/assistant/delivery-doc"):
        assistant_case_id = case_id[: -len("/assistant/delivery-doc")]
        if not store.get_case(assistant_case_id):
            return handler.send_json({"error": f"Case 不存在: {assistant_case_id}"}, status=HTTPStatus.NOT_FOUND)
        doc = AssistantService(store).delivery_doc(assistant_case_id)
        return handler.send_json({"data": doc, "indexed": True})
    if case_id.endswith("/package"):
        package_case_id = case_id[: -len("/package")]
        if not store.get_case(package_case_id):
            return handler.send_json({"error": f"Case 不存在: {package_case_id}"}, status=HTTPStatus.NOT_FOUND)
        package = DeliveryService(store, runtime_root, config_path=config_path).latest_package(package_case_id)
        if not package:
            return handler.send_json({"error": "尚未生成交付包"}, status=HTTPStatus.NOT_FOUND)
        return handler.send_json({"data": package, "indexed": True})
    if case_id.endswith("/delivery"):
        delivery_case_id = case_id[: -len("/delivery")]
        if not store.get_case(delivery_case_id):
            return handler.send_json({"error": f"Case 不存在: {delivery_case_id}"}, status=HTTPStatus.NOT_FOUND)
        report = DeliveryService(store, runtime_root, config_path=config_path).evaluate(delivery_case_id)
        return handler.send_json({"data": report, "indexed": True})
    if case_id.endswith("/approvals") and not case_id.endswith("/approvals/"):
        approval_case_id = case_id[: -len("/approvals")]
        if not store.get_case(approval_case_id):
            return handler.send_json({"error": f"Case 不存在: {approval_case_id}"}, status=HTTPStatus.NOT_FOUND)
        service = ApprovalService(store)
        return handler.send_json(
            {
                "data": service.list(approval_case_id),
                "summary": service.summary(approval_case_id),
                "indexed": True,
            }
        )
    if case_id.endswith("/timeline"):
        case_id = case_id[: -len("/timeline")]
        if not _indexed(db_path):
            return handler.send_json({"error": "索引尚未建立", "indexed": False}, status=HTTPStatus.NOT_FOUND)
        if not store.get_case(case_id):
            return handler.send_json({"error": f"Case 不存在: {case_id}", "indexed": True}, status=HTTPStatus.NOT_FOUND)
        return handler.send_json({"data": store.list_case_events(case_id), "indexed": True})
    if case_id.endswith("/state"):
        case_id = case_id[: -len("/state")]
        if not _indexed(db_path):
            return handler.send_json({"error": "索引尚未建立", "indexed": False}, status=HTTPStatus.NOT_FOUND)
        read_model = store.get_case(case_id)
        if not read_model:
            return handler.send_json({"error": f"Case 不存在: {case_id}", "indexed": True}, status=HTTPStatus.NOT_FOUND)
        return handler.send_json(
            {
                "data": {
                    "case": store.get_delivery_case(case_id),
                    "read_model": read_model,
                },
                "indexed": True,
            }
        )
    if case_id.endswith("/readiness"):
        case_id = case_id[: -len("/readiness")]
        if not case_id or "/" in case_id:
            return handler.send_json({"error": "无效的 case_id"}, status=HTTPStatus.BAD_REQUEST)
        if not indexed:
            return handler.send_json({"error": "索引尚未建立", "indexed": False}, status=HTTPStatus.NOT_FOUND)
        try:
            result = ReadinessService(store, runtime_root, config_path=config_path).evaluate(case_id)
        except KeyError:
            return handler.send_json({"error": f"Case 不存在: {case_id}", "indexed": True}, status=HTTPStatus.NOT_FOUND)
        return handler.send_json({"data": result, "indexed": True})
    if not case_id or "/" in case_id:
        return handler.send_json({"error": "无效的 case_id"}, status=HTTPStatus.BAD_REQUEST)
    if not indexed:
        return handler.send_json({"error": "索引尚未建立", "indexed": False}, status=HTTPStatus.NOT_FOUND)
    case = store.get_case(case_id)
    if not case:
        return handler.send_json({"error": f"Case 不存在: {case_id}", "indexed": True}, status=HTTPStatus.NOT_FOUND)
    return handler.send_json(
        {
            "data": {
                "case": case,
                "targets": store.case_targets(case_id),
                "issues": store.list_issues(case_id=case_id),
                "runs": store.list_runs(case_id=case_id),
                "artifacts": store.list_artifacts(case_id=case_id),
                "drilldowns": store.list_drilldowns(case_id=case_id),
            },
            "indexed": True,
        }
    )


def handle_issue_get(handler, parsed, db_path: Path):
    store = _store(db_path)
    if not _indexed(db_path):
        return handler.send_json({"data": [], "indexed": False})
    path = parsed.path.rstrip("/")
    service = IssueService(store)
    if path != "/api/issues":
        issue_id = unquote(path[len("/api/issues/") :])
        try:
            data = service.get(issue_id)
        except KeyError:
            return handler.send_json({"error": f"Issue 不存在: {issue_id}"}, status=HTTPStatus.NOT_FOUND)
        return handler.send_json({"data": data, "indexed": True})
    rows = service.list(
        case_id=_query_one(parsed, "case_id") or None,
        env_key=_query_one(parsed, "env") or None,
        status=_query_one(parsed, "status") or None,
    )
    cause = _query_one(parsed, "cause")
    if cause:
        rows = [row for row in rows if row["cause_code"] == cause]
    return handler.send_json(
        {
            "data": rows,
            "indexed": True,
            "count": len(rows),
            "summary": service.summary(env_key=_query_one(parsed, "env") or None),
        }
    )


def handle_issue_post(handler, parsed, db_path: Path, body: dict | None = None):
    store = _store(db_path)
    if not _indexed(db_path):
        return handler.send_json({"error": "索引尚未建立", "indexed": False}, status=HTTPStatus.NOT_FOUND)
    path = parsed.path.rstrip("/")
    issue_id, _, action = unquote(path[len("/api/issues/") :]).rpartition("/")
    if not issue_id or not action:
        return handler.send_json({"error": "无效的 Issue 路径"}, status=HTTPStatus.BAD_REQUEST)
    body = body or {}
    service = IssueService(store)
    try:
        if action == "evidence":
            data = service.add_evidence(
                issue_id,
                str(body.get("kind") or "note"),
                ref=str(body.get("ref") or ""),
                note=str(body.get("note") or ""),
            )
        else:
            data = service.transition(
                issue_id,
                action,
                owner=str(body.get("owner") or ""),
                note=str(body.get("note") or ""),
            )
    except KeyError:
        return handler.send_json({"error": f"Issue 不存在: {issue_id}"}, status=HTTPStatus.NOT_FOUND)
    except IssueServiceError as exc:
        return handler.send_json({"error": str(exc)}, status=HTTPStatus.BAD_REQUEST)
    return handler.send_json({"data": data, "indexed": True})


def handle_index_summary(handler, parsed, db_path: Path):
    store = _store(db_path)
    if not _indexed(db_path):
        return handler.send_json({"data": {"summary": {}, "environments": []}, "indexed": False, "db": str(db_path)})
    return handler.send_json(
        {
            "data": {
                "summary": store.summary(),
                "environments": store.environments(),
            },
            "indexed": True,
            "db": str(db_path),
        }
    )


def handle_index_rebuild(handler, runtime_root: str | Path, db_path: Path):
    try:
        body = _read_body(handler)
    except (ValueError, json.JSONDecodeError) as exc:
        return handler.send_json({"error": f"请求体不是合法 JSON: {exc}"}, status=HTTPStatus.BAD_REQUEST)
    envs = body.get("env") if isinstance(body, dict) else None
    if envs is not None and not isinstance(envs, list):
        return handler.send_json({"error": "env 必须是数组"}, status=HTTPStatus.BAD_REQUEST)
    indexer = CaseFileIndexer(runtime_root, db_path)
    results = indexer.index_all([str(item) for item in envs] if envs else None)
    return handler.send_json(
        {
            "data": results,
            "summary": indexer.store.summary(),
            "indexed": True,
            "db": str(db_path),
        }
    )


def handle_case_readiness_post(handler, parsed, db_path: Path, runtime_root: Path, config_path: Path):
    path = parsed.path.rstrip("/")
    case_id = unquote(path[len("/api/cases/") : -len("/readiness")])
    if not case_id or "/" in case_id:
        return handler.send_json({"error": "无效的 case_id"}, status=HTTPStatus.BAD_REQUEST)
    store = _store(db_path)
    if not _indexed(db_path):
        return handler.send_json({"error": "索引尚未建立", "indexed": False}, status=HTTPStatus.NOT_FOUND)
    if not store.get_case(case_id):
        return handler.send_json({"error": f"Case 不存在: {case_id}", "indexed": True}, status=HTTPStatus.NOT_FOUND)
    try:
        case = CaseService(store, runtime_root, config_path=config_path).apply_readiness(case_id)
    except KeyError:
        return handler.send_json({"error": f"Case 不存在: {case_id}", "indexed": True}, status=HTTPStatus.NOT_FOUND)
    return handler.send_json(
        {
            "data": case.to_dict(),
            "events": store.list_case_events(case_id),
            "indexed": True,
        }
    )


def handle_case_approval_post(handler, parsed, db_path: Path, body: dict | None = None):
    path = parsed.path.rstrip("/")
    case_id = unquote(path[len("/api/cases/") : -len("/approvals")])
    store = _store(db_path)
    if not _indexed(db_path):
        return handler.send_json({"error": "索引尚未建立", "indexed": False}, status=HTTPStatus.NOT_FOUND)
    body = body or {}
    try:
        approval = ApprovalService(store).create(
            case_id,
            target=str(body.get("target") or ""),
            decision=str(body.get("decision") or "approved"),
            reviewer=str(body.get("reviewer") or ""),
            checklist=list(body.get("checklist") or []),
            sql_hash=str(body.get("sql_hash") or ""),
            file_hash=str(body.get("file_hash") or ""),
            note=str(body.get("note") or ""),
        )
    except KeyError:
        return handler.send_json({"error": f"Case 不存在: {case_id}"}, status=HTTPStatus.NOT_FOUND)
    except ApprovalServiceError as exc:
        return handler.send_json({"error": str(exc)}, status=HTTPStatus.BAD_REQUEST)
    return handler.send_json({"data": approval, "indexed": True})


def handle_case_delivery_post(handler, parsed, db_path: Path, runtime_root: Path, config_path: Path, action: str):
    suffix = f"/{action}"
    case_id = unquote(parsed.path.rstrip("/")[: -len(suffix)][len("/api/cases/") :])
    store = _store(db_path)
    if not _indexed(db_path) or not store.get_case(case_id):
        return handler.send_json({"error": f"Case 不存在: {case_id}"}, status=HTTPStatus.NOT_FOUND)
    service = DeliveryService(store, runtime_root, config_path=config_path)
    try:
        if action == "manifest":
            data = service.build_manifest(case_id)
        elif action == "package":
            data = service.package(case_id)
        else:
            data = service.deliver(case_id)
    except DeliveryBlocked as exc:
        return handler.send_json({"error": str(exc), "blockers": exc.blockers}, status=HTTPStatus.CONFLICT)
    except KeyError:
        return handler.send_json({"error": f"Case 不存在: {case_id}"}, status=HTTPStatus.NOT_FOUND)
    return handler.send_json({"data": data, "indexed": True})


def handle_case_package_download(handler, parsed, db_path: Path, runtime_root: Path, config_path: Path):
    path = parsed.path.rstrip("/")
    case_id = unquote(path[: -len("/package/download")][len("/api/cases/") :])
    store = _store(db_path)
    if not store.get_case(case_id):
        return handler.send_json({"error": f"Case 不存在: {case_id}"}, status=HTTPStatus.NOT_FOUND)
    package = DeliveryService(store, runtime_root, config_path=config_path).latest_package(case_id)
    if not package or not package.get("exists"):
        return handler.send_json({"error": "尚未生成交付包"}, status=HTTPStatus.NOT_FOUND)
    target = Path(package["path"])
    body = target.read_bytes()
    handler.send_response(HTTPStatus.OK)
    handler.send_header("Content-Type", "application/zip")
    handler.send_header("Content-Disposition", f'attachment; filename="{case_id}.zip"')
    handler.send_header("Content-Length", str(len(body)))
    handler.send_header("X-Content-SHA256", package.get("sha256") or "")
    handler.send_header("Cache-Control", "no-store")
    handler.end_headers()
    handler.wfile.write(body)
    return None


def handle_case_assistant_post(handler, parsed, db_path: Path, body: dict | None = None):
    path = parsed.path.rstrip("/")
    case_id = unquote(path[: -len("/assistant/attribution")][len("/api/cases/") :])
    store = _store(db_path)
    if not _indexed(db_path) or not store.get_case(case_id):
        return handler.send_json({"error": f"Case 不存在: {case_id}"}, status=HTTPStatus.NOT_FOUND)
    use_llm = bool((body or {}).get("use_llm", False))
    return handler.send_json(
        {"data": AssistantService(store).attribution(case_id, use_llm=use_llm), "indexed": True}
    )


def _read_body(handler) -> dict:
    length = int(handler.headers.get("Content-Length") or 0)
    if length <= 0:
        return {}
    raw = handler.rfile.read(length)
    data = json.loads(raw.decode("utf-8"))
    return data if isinstance(data, dict) else {}


def _int_param(parsed, name: str, default: int, *, minimum: int, maximum: int) -> int:
    raw = _query_one(parsed, name)
    try:
        value = int(raw) if raw else default
    except ValueError:
        value = default
    return max(minimum, min(value, maximum))
