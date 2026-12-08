import argparse
import json
import sys
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

import df_export_transform_sql as df  # noqa: E402


def try_call(session: df.AuthSession, method: str, path: str, data: dict[str, Any] | None = None) -> dict[str, Any]:
    try:
        result = df.request_json(session, method, path, data)
        return {"ok": True, "method": method, "path": path, "result": result}
    except SystemExit as exc:
        return {"ok": False, "method": method, "path": path, "error": str(exc)}


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--config", required=True)
    parser.add_argument("--base-url")
    parser.add_argument("--group-id", required=True)
    parser.add_argument("--out", required=True)
    args = parser.parse_args()
    session = df.build_login_session(args)
    probes = [
        ("GET", f"/dataIntegration/api/v1/dfDiJobGroup/get/{args.group_id}", None),
        ("POST", "/dataIntegration/api/v1/dfDiJobGroup/list", {"pageNum": 1, "pageSize": 10, "queryParams": {"F_isDel_eq": 0}}),
        ("POST", "/dataIntegration/api/v1/dfDiJobGroup/page", {"pageNum": 1, "pageSize": 10, "queryParams": {"F_isDel_eq": 0}}),
        ("POST", "/dataIntegration/api/v1/dfDiJobGroup/pageList", {"pageNum": 1, "pageSize": 10, "queryParams": {"F_isDel_eq": 0}}),
    ]
    rows = [try_call(session, method, path, data) for method, path, data in probes]
    out = Path(args.out)
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(rows, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps([{"method": r["method"], "path": r["path"], "ok": r["ok"], "error": r.get("error")} for r in rows], ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
