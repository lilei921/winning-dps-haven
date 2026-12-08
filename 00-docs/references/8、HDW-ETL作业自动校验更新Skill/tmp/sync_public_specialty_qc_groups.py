import argparse
import json
import sys
from datetime import datetime
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

import df_export_transform_sql as df  # noqa: E402


BASE = ROOT / "runs" / "df_theme_category_sync_20260706"


def load(path: Path) -> Any:
    return json.loads(path.read_text(encoding="utf-8"))


def write(path: Path, value: Any) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2), encoding="utf-8")


def save_group(session: df.AuthSession, payload: dict[str, Any]) -> dict[str, Any]:
    return df.request_json(session, "POST", "/dataIntegration/api/v1/dfDiJobGroup/save", payload)


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--config", required=True)
    parser.add_argument("--base-url")
    parser.add_argument("--execute", action="store_true")
    parser.add_argument("--stamp", default=datetime.now().strftime("%Y%m%d_%H%M%S"))
    args = parser.parse_args()

    plan = load(BASE / "specialty_qc_group_sync_plan.json")
    out_dir = BASE / f"public_specialty_qc_sync_{args.stamp}"
    out_dir.mkdir(parents=True, exist_ok=True)

    operations: list[dict[str, Any]] = []
    for row in plan["update"]:
        payload = row["payload"]
        operations.append(
            {
                "action": "update",
                "id": payload.get("id"),
                "jobGroupName": payload.get("jobGroupName"),
                "changedFields": row["changedFields"],
                "payload": payload,
            }
        )
    for row in plan["extra"]:
        payload = dict(row)
        raw = None
        public_groups = load(BASE / "public_before" / "groups.json")
        for group in public_groups:
            if str(group.get("jobGroupId")) == str(row["id"]):
                raw = dict(group["raw"])
                break
        if raw is None:
            raise SystemExit(f"extra group not found in public_before: {row['id']}")
        raw["themeId"] = "-1"
        operations.append(
            {
                "action": "move_out_of_specialty_qc",
                "id": raw.get("id"),
                "jobGroupName": raw.get("jobGroupName"),
                "jobCount": row["jobCount"],
                "payload": raw,
            }
        )

    write(out_dir / "operations.json", operations)
    if not args.execute:
        print(json.dumps({"dryRun": True, "operationCount": len(operations), "outDir": str(out_dir)}, ensure_ascii=False, indent=2))
        return 0

    session = df.build_login_session(args)
    results = []
    for op in operations:
        response = save_group(session, op["payload"])
        results.append(
            {
                "action": op["action"],
                "id": op["id"],
                "jobGroupName": op["jobGroupName"],
                "success": response.get("success"),
                "response": response,
            }
        )
        if not response.get("success"):
            write(out_dir / "save_results.json", results)
            raise SystemExit(f"group save failed for {op['id']}: {response}")

    write(out_dir / "save_results.json", results)
    print(
        json.dumps(
            {
                "dryRun": False,
                "operationCount": len(operations),
                "successCount": sum(1 for row in results if row["success"]),
                "outDir": str(out_dir),
                "saveResults": str(out_dir / "save_results.json"),
            },
            ensure_ascii=False,
            indent=2,
        )
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
