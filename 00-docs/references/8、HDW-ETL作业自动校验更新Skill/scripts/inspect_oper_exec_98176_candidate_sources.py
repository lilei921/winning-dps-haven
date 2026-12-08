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
    "table_counts": """
        select 'ods_win60.inp_cli_order' as table_name, count(*) from ods_win60.inp_cli_order
        union all
        select 'ods_win60.inp_cli_order_item', count(*) from ods_win60.inp_cli_order_item
        union all
        select 'ods_win60.inp_surgical_plan', count(*) from ods_win60.inp_surgical_plan
    """,
    "surgical_plan_direct_flags": """
        select
            count(*) as total,
            count(*) filter (where planned_reoperation_flag::text not in ('', '0') and planned_reoperation_flag is not null) as planned_reoperation_hit,
            count(*) filter (where blood_preparation_flag::text not in ('', '0') and blood_preparation_flag is not null) as blood_preparation_hit,
            count(*) filter (where has_blood_preparation_flag::text not in ('', '0') and has_blood_preparation_flag is not null) as has_blood_preparation_hit,
            count(*) filter (where infected_flag::text not in ('', '0') and infected_flag is not null) as infected_hit,
            count(*) filter (where special_infection_flag::text not in ('', '0') and special_infection_flag is not null) as special_infection_hit,
            count(*) filter (where major_surgery_flag::text not in ('', '0') and major_surgery_flag is not null) as major_surgery_hit,
            count(*) filter (where use_antibiotic_flag::text not in ('', '0') and use_antibiotic_flag is not null) as use_antibiotic_hit,
            count(*) filter (where day_surgery_flag::text not in ('', '0') and day_surgery_flag is not null) as day_surgery_hit,
            count(*) filter (where mis_code is not null) as mis_code_hit,
            count(*) filter (where surgical_instruments_name is not null and trim(surgical_instruments_name) <> '') as surgical_instruments_hit,
            count(*) filter (where surgical_schedule_content is not null and trim(surgical_schedule_content) <> '') as schedule_content_hit,
            count(*) filter (where consecutive_operation_flag::text not in ('', '0') and consecutive_operation_flag is not null) as consecutive_operation_hit,
            count(*) filter (where delay_submit_flag::text not in ('', '0') and delay_submit_flag is not null) as delay_submit_hit
        from ods_win60.inp_surgical_plan
    """,
    "order_item_direct_flags": """
        select
            count(*) as total,
            count(*) filter (where day_surgery_flag::text not in ('', '0') and day_surgery_flag is not null) as day_surgery_hit,
            count(*) filter (where antibactrl_level_code is not null) as antibactrl_level_hit,
            count(*) filter (where antibact_surg_prev_class_code is not null) as antibact_surg_prev_hit,
            count(*) filter (where surgery_icd9_cm3_no is not null and trim(surgery_icd9_cm3_no) <> '') as surgery_icd9_no_hit,
            count(*) filter (where surgery_order_id is not null) as surgery_order_hit,
            count(*) filter (where surgery_icd9_cm3_no ~ '^(00|33|37|39|50|51|52|55|65|85)' or coalesce(order_item_content,'') ~ '(移植|移植术|肾移植|肝移植|心脏移植|肺移植|造血干细胞移植)') as transplant_text_hit,
            count(*) filter (where coalesce(order_item_content,'') ~ '(机器人|人工智能|AI|达芬奇|辅助)') as ai_text_hit,
            count(*) filter (where coalesce(order_item_content,'') ~ '(中转|转开腹|转开放|转换)') as convert_text_hit,
            count(*) filter (where site_of_infection_desc is not null and trim(site_of_infection_desc) <> '') as infection_desc_hit
        from ods_win60.inp_cli_order_item
    """,
    "order_direct_flags": """
        select
            count(*) as total,
            count(*) filter (where surgical_plan_id is not null) as surgical_plan_link_hit,
            count(*) filter (where use_in_operating_flag::text not in ('', '0') and use_in_operating_flag is not null) as use_in_operating_hit,
            count(*) filter (where temp_medi_ord_supp_flag::text not in ('', '0') and temp_medi_ord_supp_flag is not null) as temp_order_supp_hit,
            count(*) filter (where clinical_summary is not null and trim(clinical_summary) <> '') as clinical_summary_hit,
            count(*) filter (where exam_purpose is not null and trim(exam_purpose) <> '') as exam_purpose_hit,
            count(*) filter (where notes is not null and trim(notes) <> '') as notes_hit
        from ods_win60.inp_cli_order
    """,
    "surgical_plan_value_samples": """
        select
            planned_reoperation_flag::text,
            day_surgery_flag::text,
            major_surgery_flag::text,
            use_antibiotic_flag::text,
            infected_flag::text,
            mis_code::text,
            count(*)
        from ods_win60.inp_surgical_plan
        group by 1,2,3,4,5,6
        order by count(*) desc
        limit 30
    """,
    "ai_sample_text": """
        select surgical_instruments_name, surgical_schedule_content, count(*)
        from ods_win60.inp_surgical_plan
        where coalesce(surgical_instruments_name,'') ~ '(机器人|人工智能|AI|达芬奇|辅助)'
           or coalesce(surgical_schedule_content,'') ~ '(机器人|人工智能|AI|达芬奇|辅助)'
        group by 1,2
        order by count(*) desc
        limit 20
    """,
    "transplant_sample_text": """
        select surgery_icd9_cm3_no, cs_name, order_item_content, count(*)
        from ods_win60.inp_cli_order_item
        where surgery_icd9_cm3_no ~ '^(00|33|37|39|50|51|52|55|65|85)'
           or coalesce(order_item_content,'') ~ '(移植|移植术|肾移植|肝移植|心脏移植|肺移植|造血干细胞移植)'
        group by 1,2,3
        order by count(*) desc
        limit 20
    """,
}


def main() -> None:
    conn = open_connection()
    conn.set_session(readonly=True, autocommit=True)
    cur = conn.cursor()
    payload = {}
    for name, sql in QUERIES.items():
        try:
            cur.execute(sql)
            payload[name] = cur.fetchall()
        except Exception as exc:
            payload[name] = {"error": str(exc)}
    cur.close()
    conn.close()
    print(json.dumps(payload, ensure_ascii=False, default=str, indent=2))


if __name__ == "__main__":
    main()
