import json
from pathlib import Path
from typing import Any


ROOT = Path(__file__).resolve().parents[1]
BASE = ROOT / "runs" / "df_theme_category_sync_20260706"


def load(path: Path) -> Any:
    return json.loads(path.read_text(encoding="utf-8"))


def specialty(groups: list[dict[str, Any]]) -> list[dict[str, Any]]:
    return [row for row in groups if row.get("themeName") in ("专科质控", "涓撶璐ㄦ帶")]


def main() -> int:
    test = specialty(load(BASE / "test" / "groups.json"))
    pub = specialty(load(BASE / "public_before" / "groups.json"))
    pub_jobs = load(BASE / "public_before" / "parent_jobs.json")
    pub_jobs_by_group: dict[str, list[dict[str, Any]]] = {}
    for job in pub_jobs:
        gid = str(job.get("jobGroupId")) if job.get("jobGroupId") is not None else ""
        pub_jobs_by_group.setdefault(gid, []).append(job)

    test_by_name = {row["jobGroupName"]: row for row in test}
    pub_by_name = {row["jobGroupName"]: row for row in pub}
    test_by_id = {str(row["jobGroupId"]): row for row in test}
    pub_by_id = {str(row["jobGroupId"]): row for row in pub}
    public_theme_id = pub[0]["themeId"] if pub else None
    public_org_id = pub[0]["raw"].get("orgId") if pub else None

    matched_pairs: list[tuple[dict[str, Any], dict[str, Any]]] = []
    matched_test_ids: set[str] = set()
    matched_pub_ids: set[str] = set()
    for gid in sorted(test_by_id.keys() & pub_by_id.keys()):
        matched_pairs.append((test_by_id[gid], pub_by_id[gid]))
        matched_test_ids.add(gid)
        matched_pub_ids.add(gid)
    for name in sorted(test_by_name.keys() & pub_by_name.keys()):
        src = test_by_name[name]
        dst = pub_by_name[name]
        src_id = str(src["jobGroupId"])
        dst_id = str(dst["jobGroupId"])
        if src_id in matched_test_ids or dst_id in matched_pub_ids:
            continue
        matched_pairs.append((src, dst))
        matched_test_ids.add(src_id)
        matched_pub_ids.add(dst_id)

    create = []
    for gid in sorted(set(test_by_id.keys()) - matched_test_ids):
        row = test_by_id[gid]
        create.append(
            {
                "action": "create",
                "jobGroupName": row["jobGroupName"],
                "jobGroupDesc": row["raw"].get("jobGroupDesc") or row["jobGroupName"],
                "themeId": public_theme_id,
                "orgId": public_org_id,
                "orderNum": row["raw"].get("orderNum", 0),
            }
        )

    update = []
    for src_row, dst_row in matched_pairs:
        src = src_row["raw"]
        dst = dst_row["raw"]
        desired = {
            **dst,
            "jobGroupName": src.get("jobGroupName"),
            "jobGroupDesc": src.get("jobGroupDesc") or src.get("jobGroupName"),
            "themeId": public_theme_id,
            "orgId": public_org_id,
            "orderNum": src.get("orderNum", 0),
        }
        changed_fields = [
            key
            for key in ("jobGroupName", "jobGroupDesc", "themeId", "orgId", "orderNum")
            if str(dst.get(key)) != str(desired.get(key))
        ]
        if changed_fields:
            update.append(
                {
                    "action": "update",
                    "id": str(dst["id"]),
                    "jobGroupName": desired["jobGroupName"],
                    "changedFields": changed_fields,
                    "before": {key: dst.get(key) for key in changed_fields},
                    "after": {key: desired.get(key) for key in changed_fields},
                    "payload": desired,
                }
            )

    extra = []
    for gid in sorted(set(pub_by_id.keys()) - matched_pub_ids):
        row = pub_by_id[gid]
        jobs = pub_jobs_by_group.get(str(row["jobGroupId"]), [])
        extra.append(
            {
                "action": "extra_review",
                "id": str(row["jobGroupId"]),
                "jobGroupName": row["jobGroupName"],
                "jobGroupDesc": row["raw"].get("jobGroupDesc"),
                "jobCount": len(jobs),
                "jobs": [{"id": job.get("id"), "jobName": job.get("jobName")} for job in jobs],
            }
        )

    plan = {
        "publicThemeId": public_theme_id,
        "publicOrgId": public_org_id,
        "testCount": len(test),
        "publicBeforeCount": len(pub),
        "createCount": len(create),
        "updateCount": len(update),
        "extraCount": len(extra),
        "extraWithJobsCount": sum(1 for row in extra if row["jobCount"] > 0),
        "create": create,
        "update": update,
        "extra": extra,
    }
    out = BASE / "specialty_qc_group_sync_plan.json"
    out.write_text(json.dumps(plan, ensure_ascii=False, indent=2), encoding="utf-8")
    print(
        json.dumps(
            {k: plan[k] for k in ("testCount", "publicBeforeCount", "createCount", "updateCount", "extraCount", "extraWithJobsCount")},
            ensure_ascii=False,
            indent=2,
        )
    )
    print(out)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
