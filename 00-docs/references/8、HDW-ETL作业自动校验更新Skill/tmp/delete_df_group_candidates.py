import argparse
import json
import sys
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

import df_export_transform_sql as df  # noqa: E402


def call(session: df.AuthSession, method: str, path: str, data: dict[str, Any] | None = None) -> dict[str, Any]:
    try:
        result = df.request_json(session, method, path, data)
        return {"ok": True, "method": method, "path": path, "data": data, "result": result}
    except SystemExit as exc:
        return {"ok": False, "method": method, "path": path, "data": data, "error": str(exc)}


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--config", required=True)
    parser.add_argument("--base-url")
    parser.add_argument("--group-id", required=True)
    parser.add_argument("--out", required=True)
    parser.add_argument("--execute", action="store_true")
    args = parser.parse_args()
    session = df.build_login_session(args)
    probes: list[tuple[str, str, dict[str, Any] | None]] = [
        ("POST", f"/dataIntegration/api/v1/dfDiJobGroup/delete/{args.group_id}", None),
        ("DELETE", f"/dataIntegration/api/v1/dfDiJobGroup/delete/{args.group_id}", None),
        ("GET", f"/dataIntegration/api/v1/dfDiJobGroup/delete/{args.group_id}", None),
        ("POST", "/dataIntegration/api/v1/dfDiJobGroup/delete", {"id": args.group_id}),
        ("POST", "/dataIntegration/api/v1/dfDiJobGroup/delete", {"ids": [args.group_id]}),
        ("POST", f"/dataIntegration/api/v1/dfDiJobGroup/remove/{args.group_id}", None),
    ]
    rows = []
    for method, path, data in probes:
        row = call(session, method, path, data)
        rows.append(row)
        if row["ok"] and isinstance(row.get("result"), dict) and row["result"].get("success"):
            break
        if args.execute:
            # In execute mode, stop at the first existing endpoint response even if business validation failed.
            if row["ok"] or "HTTP 404" not in row.get("error", ""):
                break
    out = Path(args.out)
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(rows, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps([{"method": r["method"], "path": r["path"], "ok": r["ok"], "success": (r.get("result") or {}).get("success") if isinstance(r.get("result"), dict) else None, "error": r.get("error")} for r in rows], ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
