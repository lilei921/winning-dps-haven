import json
from pathlib import Path

import psycopg2
from psycopg2.extras import RealDictCursor


ROOT = Path(__file__).resolve().parents[1]
CONFIG = ROOT / "config" / "postgresql_connections.json"


def connect():
    cfg = json.loads(CONFIG.read_text(encoding="utf-8"))["connections"]["hdw"]
    return psycopg2.connect(
        host=cfg["host"],
        port=cfg["port"],
        dbname=cfg["database"],
        user=cfg["user"],
        password=cfg["password"],
        connect_timeout=cfg.get("connect_timeout", 10),
    )


def main():
    conn = connect()
    conn.autocommit = False
    try:
        with conn.cursor(cursor_factory=RealDictCursor) as cur:
            cur.execute("SET statement_timeout TO '60s'")
            cur.execute(
                """
                SELECT
                    n.nspname AS schema_name,
                    c.relname AS table_name,
                    con.conname AS constraint_name,
                    pg_get_constraintdef(con.oid) AS constraint_def,
                    array_agg(a.attname ORDER BY k.ord) AS key_columns
                FROM pg_constraint con
                JOIN pg_class c ON c.oid = con.conrelid
                JOIN pg_namespace n ON n.oid = c.relnamespace
                JOIN unnest(con.conkey) WITH ORDINALITY AS k(attnum, ord) ON TRUE
                JOIN pg_attribute a ON a.attrelid = con.conrelid AND a.attnum = k.attnum
                WHERE con.conname = 'pk_c7013401004'
                GROUP BY n.nspname, c.relname, con.conname, con.oid
                """
            )
            constraint = cur.fetchone()
            print("constraint=", dict(constraint) if constraint else None)

            cur.execute("DROP TABLE IF EXISTS tmp.tmp_debug_nis_hrc_candidate")
            cur.execute(
                """
                CREATE TABLE tmp.tmp_debug_nis_hrc_candidate AS
                SELECT
                    t.emp_id,
                    t.emp_no,
                    t.emp_name,
                    t.hosp_code,
                    t.dept_code,
                    t.dept_name,
                    t.work_dept_code,
                    t.work_dept_name,
                    t.lake_modified_at,
                    t.lake_del_flag,
                    osn.node_id AS org_node_id,
                    osn.ward_code,
                    osn.ward_name AS osn_ward_name,
                    osn.dept_code AS osn_dept_code,
                    osn.dept_name AS osn_dept_name,
                    t.emp_id::varchar AS report_detail_id,
                    TO_CHAR(NOW(), 'YYYYMMDD') AS stat_date_at,
                    bop.id AS hosp_scope_soid,
                    bop.id AS hospital_soid,
                    'WN_NIS'::varchar AS sys_soid
                FROM ods_nms.nsqi_nhrs_employee t
                INNER JOIN public.basedata_organization bop
                    ON t.hosp_code = bop.code
                    AND bop.is_del = '0'
                LEFT JOIN ods_nms.nsqi_org_structure_node osn
                    ON t.hosp_code = osn.hosp_code
                    AND (
                        t.work_dept_code = osn.dept_code
                        OR t.dept_code = osn.dept_code
                        OR t.work_dept_code = osn.ward_code
                        OR t.work_dept_name = osn.dept_name
                        OR t.dept_name = osn.dept_name
                    )
                """
            )
            cur.execute(
                """
                SELECT COUNT(*) AS candidate_rows,
                       COUNT(DISTINCT (report_detail_id, stat_date_at, hosp_scope_soid, hospital_soid, sys_soid)) AS distinct_pk_rows
                FROM tmp.tmp_debug_nis_hrc_candidate
                """
            )
            print("candidate_counts=", dict(cur.fetchone()))

            cur.execute(
                """
                SELECT
                    report_detail_id,
                    stat_date_at,
                    hosp_scope_soid,
                    hospital_soid,
                    sys_soid,
                    COUNT(*) AS row_count,
                    COUNT(DISTINCT org_node_id) AS org_node_count,
                    STRING_AGG(DISTINCT COALESCE(org_node_id::varchar, '<null>'), ', ' ORDER BY COALESCE(org_node_id::varchar, '<null>')) AS org_node_ids,
                    STRING_AGG(DISTINCT COALESCE(osn_dept_name, '<null>'), ' | ' ORDER BY COALESCE(osn_dept_name, '<null>')) AS osn_dept_names,
                    STRING_AGG(DISTINCT COALESCE(osn_ward_name, '<null>'), ' | ' ORDER BY COALESCE(osn_ward_name, '<null>')) AS osn_ward_names
                FROM tmp.tmp_debug_nis_hrc_candidate
                GROUP BY report_detail_id, stat_date_at, hosp_scope_soid, hospital_soid, sys_soid
                HAVING COUNT(*) > 1
                ORDER BY COUNT(*) DESC, report_detail_id
                LIMIT 20
                """
            )
            print("duplicate_examples=")
            for row in cur.fetchall():
                print(dict(row))

            cur.execute(
                """
                SELECT COUNT(*) AS duplicate_pk_count
                FROM (
                    SELECT report_detail_id, stat_date_at, hosp_scope_soid, hospital_soid, sys_soid
                    FROM tmp.tmp_debug_nis_hrc_candidate
                    GROUP BY report_detail_id, stat_date_at, hosp_scope_soid, hospital_soid, sys_soid
                    HAVING COUNT(*) > 1
                ) d
                """
            )
            print("duplicate_group_count=", dict(cur.fetchone()))
    finally:
        conn.rollback()
        conn.close()


if __name__ == "__main__":
    main()
