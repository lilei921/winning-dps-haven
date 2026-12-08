import json
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
BASE = ROOT / "runs" / "df_theme_category_sync_20260706"


def groups(path: Path) -> list[dict]:
    data = json.loads(path.read_text(encoding="utf-8"))
    return [row for row in data if row.get("themeName") == "专科质控" or row.get("themeName") == "涓撶璐ㄦ帶"]


def main() -> int:
    test = groups(BASE / "test" / "groups.json")
    pub = groups(BASE / "public_before" / "groups.json")
    test_by_name = {row["jobGroupName"]: row for row in test}
    pub_by_name = {row["jobGroupName"]: row for row in pub}
    missing = [test_by_name[name] for name in test_by_name.keys() - pub_by_name.keys()]
    extra = [pub_by_name[name] for name in pub_by_name.keys() - test_by_name.keys()]
    common = sorted(test_by_name.keys() & pub_by_name.keys())
    changed_desc = [
        {
            "jobGroupName": name,
            "testDesc": test_by_name[name]["raw"].get("jobGroupDesc"),
            "publicDesc": pub_by_name[name]["raw"].get("jobGroupDesc"),
            "testOrderNum": test_by_name[name]["raw"].get("orderNum"),
            "publicOrderNum": pub_by_name[name]["raw"].get("orderNum"),
        }
        for name in common
        if (test_by_name[name]["raw"].get("jobGroupDesc"), test_by_name[name]["raw"].get("orderNum"))
        != (pub_by_name[name]["raw"].get("jobGroupDesc"), pub_by_name[name]["raw"].get("orderNum"))
    ]
    out = {
        "testCount": len(test),
        "publicCount": len(pub),
        "missingInPublicCount": len(missing),
        "extraInPublicCount": len(extra),
        "changedDescOrOrderCount": len(changed_desc),
        "missingInPublic": [
            {
                "jobGroupName": row["jobGroupName"],
                "jobGroupDesc": row["raw"].get("jobGroupDesc"),
                "orderNum": row["raw"].get("orderNum"),
            }
            for row in sorted(missing, key=lambda r: str(r["jobGroupName"]))
        ],
        "extraInPublic": [
            {
                "jobGroupName": row["jobGroupName"],
                "jobGroupDesc": row["raw"].get("jobGroupDesc"),
                "orderNum": row["raw"].get("orderNum"),
            }
            for row in sorted(extra, key=lambda r: str(r["jobGroupName"]))
        ],
        "changedDescOrOrder": changed_desc,
    }
    out_path = BASE / "specialty_qc_group_diff.json"
    out_path.write_text(json.dumps(out, ensure_ascii=False, indent=2), encoding="utf-8")
    print(json.dumps({k: out[k] for k in ["testCount", "publicCount", "missingInPublicCount", "extraInPublicCount", "changedDescOrOrderCount"]}, ensure_ascii=False, indent=2))
    print(out_path)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
