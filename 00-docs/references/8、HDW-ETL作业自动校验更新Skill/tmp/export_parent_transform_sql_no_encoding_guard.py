import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

import df_export_transform_sql as export_sql  # noqa: E402


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--job-name", required=True)
    parser.add_argument("--out-dir", required=True)
    parser.add_argument("--config", default=str(ROOT / "config" / "df_login_config.json"))
    parser.add_argument("--base-url")
    args = parser.parse_args()

    login_args = type("Args", (), {})()
    login_args.config = args.config
    login_args.base_url = args.base_url
    login_args.user_id = None
    login_args.org_id = None
    login_args.password_env = None
    login_args.encrypted_password = None
    login_args.tokey = None
    login_args.locale = None

    session = export_sql.build_login_session(login_args)
    parent = export_sql.resolve_parent_job(session, job_id=None, job_name=args.job_name)
    manifest = export_sql.export_transform_sql(
        session,
        parent,
        Path(args.out_dir),
        validate_encoding=False,
    )
    print(json.dumps({
        "outDir": manifest["outDir"],
        "parentJobName": manifest["parent"]["jobName"],
        "transformCount": len(manifest["transforms"]),
        "encodingWarnings": manifest["encodingWarnings"],
        "manifest": str(Path(manifest["outDir"]) / "manifest.json"),
    }, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
