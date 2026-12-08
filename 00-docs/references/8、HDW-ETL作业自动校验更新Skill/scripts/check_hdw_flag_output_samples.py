from __future__ import annotations

import argparse
import json
import os
from datetime import datetime
from pathlib import Path

import psycopg2
from psycopg2.extras import RealDictCursor


ROOT = Path(__file__).resolve().parents[1]
DEFAULT_DB_CONFIG_PATH = ROOT / "config" / "postgresql_connections.json"


def load_connection_config(path: str | Path, connection_name: str | None) -> dict[str, object]:
    config_path = Path(path)
    config = json.loads(config_path.read_text(encoding="utf-8"))
    connections = config.get("connections", {})
    selected_name = connection_name or config.get("default_connection")
    if not selected_name:
        raise SystemExit(f"Database default_connection is missing in {config_path}")
    selected = connections.get(selected_name)
    if not isinstance(selected, dict):
        raise SystemExit(f"Database connection '{selected_name}' not found in {config_path}")
    return selected


def connection_password(config: dict[str, object]) -> str:
    password = config.get("password")
    if password:
        return str(password)
    password_env = config.get("password_env")
    if password_env and os.getenv(str(password_env)):
        return os.environ[str(password_env)]
    raise SystemExit("Database password is not configured in config/postgresql_connections.json.")


def count_flag_sql(flag_exprs: dict[str, str], from_sql: str) -> str:
    pieces = ["COUNT(*) AS total_rows"]
    for flag, expr in flag_exprs.items():
        pieces.append(f"COUNT(*) FILTER (WHERE ({expr}) = '98175') AS {flag}__yes")
        pieces.append(f"COUNT(*) FILTER (WHERE ({expr}) = '98176') AS {flag}__no")
    return "SELECT\n  " + ",\n  ".join(pieces) + "\n" + from_sql


def run_query(cur: RealDictCursor, name: str, sql: str) -> dict[str, object]:
    cur.execute(sql)
    row = dict(cur.fetchone() or {})
    total = int(row.pop("total_rows", 0) or 0)
    flags = []
    for key in sorted(row):
        if not key.endswith("__yes"):
            continue
        flag = key.removesuffix("__yes")
        yes = int(row.get(f"{flag}__yes") or 0)
        no = int(row.get(f"{flag}__no") or 0)
        flags.append(
            {
                "flag": flag,
                "yes_rows": yes,
                "no_rows": no,
                "has_yes": yes > 0,
            }
        )
    return {"name": name, "total_rows": total, "flags": flags}


def main() -> None:
    parser = argparse.ArgumentParser(description="Read-only sample checks for repaired HDW flag logic")
    parser.add_argument("--db-config", default=str(DEFAULT_DB_CONFIG_PATH))
    parser.add_argument("--db-connection")
    parser.add_argument("--host")
    parser.add_argument("--port", type=int)
    parser.add_argument("--database")
    parser.add_argument("--user")
    parser.add_argument("--sample-size", type=int, default=5000)
    parser.add_argument("--out-dir", default="runs/hdw_sql_validation")
    args = parser.parse_args()

    db_config = load_connection_config(args.db_config, args.db_connection)
    password = connection_password(db_config)
    host = args.host or os.getenv("HDW_DB_HOST") or db_config.get("host") or "172.16.252.238"
    port = int(args.port or os.getenv("HDW_DB_PORT") or db_config.get("port") or 6888)
    database = args.database or os.getenv("HDW_DB_NAME") or db_config.get("database") or "HOSPITAL_HDW"
    user = args.user or os.getenv("HDW_DB_USER") or db_config.get("user") or "dbadmin"
    connect_timeout = int(db_config.get("connect_timeout") or 10)

    conn = psycopg2.connect(
        host=host,
        port=port,
        dbname=database,
        user=user,
        password=password,
        connect_timeout=connect_timeout,
    )
    conn.set_session(readonly=True, autocommit=True)

    anes_flags = {
        "anes_count_flag": "'98175'",
        "anes_dept_flag": "CASE WHEN COALESCE(a.deptname, '') LIKE '%麻醉%' THEN '98175' ELSE '98176' END",
        "regional_anes_flag": "CASE WHEN COALESCE(e.anaestypedetail::text, '') ~ '(区域|阻滞|神经|椎管|硬膜外|腰麻|蛛网膜|腰硬)' THEN '98175' ELSE '98176' END",
        "nerve_block_flag": "CASE WHEN COALESCE(e.anaestypedetail::text, '') ~ '(神经|臂丛|阻滞)' THEN '98175' ELSE '98176' END",
        "intraspinal_anes_flag": "CASE WHEN COALESCE(e.anaestypedetail::text, '') ~ '(椎管|硬膜外|腰麻|蛛网膜|腰硬)' THEN '98175' ELSE '98176' END",
        "pre_visit_flag": "CASE WHEN COALESCE(e.pre_ane_visit_selective::text, '') = '1' OR TRIM(COALESCE(e.pre_ane_visit_reason::text, '')) <> '' THEN '98175' ELSE '98176' END",
        "temp_monitor_flag": "CASE WHEN TRIM(COALESCE(c.t::text, '')) <> '' OR TRIM(COALESCE(e.during_anes_low_temp::text, '')) <> '' OR TRIM(COALESCE(e.during_low_temp_reason::text, '')) <> '' THEN '98175' ELSE '98176' END",
        "intraop_trans_flag": "CASE WHEN COALESCE(e.allogneic_blood_transfusion::text, '') = '1' OR COALESCE(e.blood_transfusion_400::text, '') = '1' OR (COALESCE(c.blood::text, '') ~ '^[0-9]+(\\.[0-9]+)?$' AND c.blood::numeric > 0) OR (COALESCE(c.bloodin::text, '') ~ '^[0-9]+(\\.[0-9]+)?$' AND c.bloodin::numeric > 0) OR (COALESCE(c.redsuspension::text, '') ~ '^[0-9]+(\\.[0-9]+)?$' AND c.redsuspension::numeric > 0) OR (COALESCE(c.plasma::text, '') ~ '^[0-9]+(\\.[0-9]+)?$' AND c.plasma::numeric > 0) OR (COALESCE(c.cryoprecipitate::text, '') ~ '^[0-9]+(\\.[0-9]+)?$' AND c.cryoprecipitate::numeric > 0) OR (COALESCE(c.bloodplatelet::text, '') ~ '^[0-9]+(\\.[0-9]+)?$' AND c.bloodplatelet::numeric > 0) THEN '98175' ELSE '98176' END",
        "autotrans_flag": "CASE WHEN COALESCE(e.autolog_blood_transfusn::text, '') = '1' OR COALESCE(e.autologous_blood_400::text, '') = '1' OR (COALESCE(c.autoblood::text, '') ~ '^[0-9]+(\\.[0-9]+)?$' AND c.autoblood::numeric > 0) THEN '98175' ELSE '98176' END",
        "allergy_epi_flag": "CASE WHEN COALESCE(e.severe_alrgy_in_anes::text, '') = '1' AND TRIM(COALESCE(e.intraopr_med_exec::text, '')) <> '' THEN '98175' ELSE '98176' END",
        "vas_le3_flag": "CASE WHEN COALESCE(e.analgesiaeffect::text, '') ~ '^[0-9]+(\\.[0-9]+)?$' AND e.analgesiaeffect::numeric <= 3 THEN '98175' WHEN COALESCE(e.vas_score_aft_oper::text, '') ~ '^[0-9]+(\\.[0-9]+)?$' AND e.vas_score_aft_oper::numeric <= 3 THEN '98175' ELSE '98176' END",
        "nullipara_flag": "'98176'",
    }
    anes_from = f"""
FROM (
  SELECT regoptid, deptname, lake_modified_at
  FROM ods_wn_sm.th_busi_operation_info
  ORDER BY lake_modified_at DESC NULLS LAST
  LIMIT {args.sample_size}
) a
LEFT JOIN ods_wn_sm.th_busi_anaes_quality_control e ON a.regoptid = e.regoptid
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec c ON a.regoptid = c.regoptid
"""

    oper_flags = {
        "oper_sched_flag": "CASE WHEN COALESCE(o.emergency::text, '') <> '1' AND COALESCE(sslx.codename, '') !~ '急诊' THEN '98175' ELSE '98176' END",
        "day_oper_flag": "CASE WHEN COALESCE(o.opersource::text, '') = '2' OR (COALESCE(o.opersource::text, '') NOT IN ('', '0', '1') AND COALESCE(o.emergency::text, '') <> '1') THEN '98175' ELSE '98176' END",
        "incis_c1_surg_flag": "CASE WHEN COALESCE(o.cutlevel::text, '') = '1' THEN '98175' ELSE '98176' END",
        "incis_c2_surg_flag": "CASE WHEN COALESCE(o.cutlevel::text, '') = '2' THEN '98175' ELSE '98176' END",
        "general_anes_flag": "CASE WHEN COALESCE(r.anaestype::text, '') ~ '全麻' OR COALESCE(o.designedanaesmethodname, '') ~ '全麻' OR COALESCE(o.islocalanaes::text, '') = '0' THEN '98175' ELSE '98176' END",
        "major_compl_flag": "CASE WHEN COALESCE(c.is_complication::text, '') = '1' OR COALESCE(c.death_after_oper::text, '') = '1' OR COALESCE(c.trans_to_icu_unplnd::text, '') = '1' THEN '98175' ELSE '98176' END",
        "delay_finish_oper_flag": "CASE WHEN COALESCE(s.isovertimework::text, '') = '1' THEN '98175' ELSE '98176' END",
        "major_oper_flag": "CASE WHEN o.optlevel IN ('3', '4') THEN '98175' ELSE '98176' END",
        "mini_oper_flag": "CASE WHEN COALESCE(o.designedoptname, '') ~ '(微创|腔镜|腹腔镜|胸腔镜|介入)' THEN '98175' ELSE '98176' END",
        "oper_success_flag": "CASE WHEN o.state <> '08' AND COALESCE(c.death_after_oper::text, '') <> '1' THEN '98175' ELSE '98176' END",
        "blood_prep_flag": "CASE WHEN COALESCE(c.allogneic_blood_transfusion::text, '') = '1' OR COALESCE(c.blood_transfusion_400::text, '') = '1' THEN '98175' ELSE '98176' END",
        "use_anti_flag": "CASE WHEN COALESCE(c.preopr_antibio_use::text, '') = '1' THEN '98175' ELSE '98176' END",
        "infect_flag": "CASE WHEN TRIM(COALESCE(o.infectdiagnose::text, '')) <> '' THEN '98175' ELSE '98176' END",
        "cvp_comp_flag": "CASE WHEN COALESCE(c.severe_comp_cent_venpnc::text, '') = '1' OR COALESCE(c.venipuncture_in_oper::text, '') = '1' THEN '98175' ELSE '98176' END",
        "spinal_comp_72h_flag": "CASE WHEN COALESCE(c.neu_comp_intraspin_anes::text, '') = '1' OR COALESCE(c.neu_comp_regional_anes::text, '') = '1' THEN '98175' ELSE '98176' END",
        "clinic_path_flag": "'98176'",
        "plan_reop_flag": "'98176'",
        "intraop_dev_ae_flag": "'98176'",
        "airt_surg_flag": "'98176'",
        "airt_conv_flag": "'98176'",
        "organ_txpl_oper_flag": "'98176'",
        "dbd_donor_flag": "'98176'",
        "dcd_donor_flag": "'98176'",
        "dbcd_donor_flag": "'98176'",
        "pnf_flag": "'98176'",
        "dgf_flag": "'98176'",
    }
    oper_from = f"""
FROM (
  SELECT *
  FROM ods_wn_sm.th_busi_operation_info
  ORDER BY lake_modified_at DESC NULLS LAST
  LIMIT {args.sample_size}
) o
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec r ON o.regoptid = r.regoptid
LEFT JOIN ods_wn_sm.th_busi_operation_sched s ON o.regoptid = s.regoptid
LEFT JOIN ods_wn_sm.th_busi_anaes_quality_control c ON o.regoptid = c.regoptid
LEFT JOIN ods_wn_sm.th_dict_item sslx ON o.cutlevel = sslx.codevalue AND sslx.groupid = 'operat_category_his'
LEFT JOIN ods_wn_sm.th_dict_item qkdj ON o.cutlevel = qkdj.codevalue AND qkdj.groupid = 'cutLevel_category'
"""

    outp_flags = {
        "cmpl_flag": "CASE WHEN COALESCE(c.is_complication::text, '') = '1' THEN '98175' ELSE '98176' END",
        "incis_c1_surg_flag": "CASE WHEN COALESCE(o.cutlevel::text, '') = '1' THEN '98175' ELSE '98176' END",
        "oper_cmpl_flag": "CASE WHEN COALESCE(c.is_complication::text, '') = '1' THEN '98175' ELSE '98176' END",
    }
    outp_from = f"""
FROM (
  SELECT *
  FROM ods_wn_sm.th_busi_operation_info
  ORDER BY lake_modified_at DESC NULLS LAST
  LIMIT {args.sample_size}
) o
LEFT JOIN ods_wn_sm.th_busi_anaes_quality_control c ON o.regoptid = c.regoptid
LEFT JOIN ods_wn_sm.th_dict_item qkdj ON o.cutlevel = qkdj.codevalue AND qkdj.groupid = 'cutLevel_category'
"""

    with conn.cursor(cursor_factory=RealDictCursor) as cur:
        results = [
            run_query(cur, "ANES_EXEC_QCTAG_RPT_副本", count_flag_sql(anes_flags, anes_from)),
            run_query(cur, "OPER_EXEC_QCTAG_RPT_副本", count_flag_sql(oper_flags, oper_from)),
            run_query(cur, "OUTP_QCTAG_OPER_REC_副本", count_flag_sql(outp_flags, outp_from)),
        ]

    conn.close()

    out_dir = Path(args.out_dir)
    out_dir.mkdir(parents=True, exist_ok=True)
    payload = {
        "generated_at": datetime.now().isoformat(timespec="seconds"),
        "sample_size": args.sample_size,
        "note": "只读抽样校验；98175 表示该标签命中，98176 表示未命中。",
        "results": results,
    }
    out_path = out_dir / "flag_output_sample_report.json"
    out_path.write_text(json.dumps(payload, ensure_ascii=False, indent=2), encoding="utf-8")
    print(out_path)


if __name__ == "__main__":
    main()
