from __future__ import annotations

import json
import os
from pathlib import Path

import psycopg2


ROOT = Path(__file__).resolve().parents[1]
DEFAULT_DB_CONFIG_PATH = ROOT / "config" / "postgresql_connections.json"


def load_connection_config(path: Path = DEFAULT_DB_CONFIG_PATH) -> dict[str, object]:
    config = json.loads(path.read_text(encoding="utf-8"))
    connections = config.get("connections", {})
    selected_name = config.get("default_connection")
    if not selected_name:
        raise SystemExit(f"Database default_connection is missing in {path}")
    selected = connections.get(selected_name)
    if not isinstance(selected, dict):
        raise SystemExit(f"Database connection '{selected_name}' not found in {path}")
    return selected


def open_connection():
    config = load_connection_config()
    password = config.get("password")
    password_env = config.get("password_env")
    if not password and password_env and os.getenv(str(password_env)):
        password = os.environ[str(password_env)]
    if not password:
        raise SystemExit("Database password is not configured in config/postgresql_connections.json.")
    return psycopg2.connect(
        host=os.getenv("HDW_DB_HOST") or config.get("host") or "172.16.252.238",
        port=int(os.getenv("HDW_DB_PORT") or config.get("port") or 6888),
        dbname=os.getenv("HDW_DB_NAME") or config.get("database") or "HOSPITAL_HDW",
        user=os.getenv("HDW_DB_USER") or config.get("user") or "dbadmin",
        password=str(password),
        connect_timeout=int(config.get("connect_timeout") or 10),
    )


QUERIES = {
    "opersource_all": "select opersource::text, count(*) from ods_wn_sm.th_busi_operation_info group by 1 order by 2 desc limit 20",
    "opersource_recent": "select opersource::text, count(*) from (select * from ods_wn_sm.th_busi_operation_info order by lake_modified_at desc nulls last limit 5000) t group by 1 order by 2 desc",
    "cutlevel_recent": "select o.cutlevel::text, q.codename, count(*) from (select * from ods_wn_sm.th_busi_operation_info order by lake_modified_at desc nulls last limit 5000) o left join ods_wn_sm.th_dict_item q on o.cutlevel = q.codevalue and q.groupid = 'cutLevel_category' group by 1,2 order by 3 desc limit 20",
    "optlevel_recent": "select optlevel::text, count(*) from (select * from ods_wn_sm.th_busi_operation_info order by lake_modified_at desc nulls last limit 5000) t group by 1 order by 2 desc",
    "preopr_antibio_use": "select preopr_antibio_use::text, count(*) from ods_wn_sm.th_busi_anaes_quality_control group by 1 order by 2 desc limit 20",
    "infectdiagnose_recent": "select count(*) filter (where trim(coalesce(infectdiagnose::text, '')) <> '') as non_empty, count(*) as total from (select * from ods_wn_sm.th_busi_operation_info order by lake_modified_at desc nulls last limit 5000) t",
    "anes_dept_like": "select deptname, count(*) from ods_wn_sm.th_busi_operation_info where coalesce(deptname, '') like '%麻醉%' group by 1 order by 2 desc limit 10",
    "vas_values": "select analgesiaeffect::text, vas_score_aft_oper::text, count(*) from ods_wn_sm.th_busi_anaes_quality_control group by 1,2 order by 3 desc limit 20",
    "quality_positive_rare": "select count(*) filter (where coalesce(severe_alrgy_in_anes::text,'')='1') as severe_allergy, count(*) filter (where coalesce(severe_comp_cent_venpnc::text,'')='1') as cvp_comp, count(*) filter (where coalesce(neu_comp_intraspin_anes::text,'')='1' or coalesce(neu_comp_regional_anes::text,'')='1') as spinal_comp, count(*) filter (where coalesce(preopr_antibio_use::text,'')='1') as anti_use, count(*) as total from ods_wn_sm.th_busi_anaes_quality_control",
}


def main() -> None:
    conn = open_connection()
    conn.set_session(readonly=True, autocommit=True)
    cur = conn.cursor()
    payload = {}
    for name, sql in QUERIES.items():
        cur.execute(sql)
        payload[name] = cur.fetchall()
    cur.close()
    conn.close()
    print(json.dumps(payload, ensure_ascii=False, default=str, indent=2))


if __name__ == "__main__":
    main()
