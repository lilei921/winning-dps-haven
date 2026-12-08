from __future__ import annotations

import json
import os
from pathlib import Path

import psycopg2
from psycopg2.extras import RealDictCursor


ROOT = Path(__file__).resolve().parents[1]
CONFIG = ROOT / "config" / "postgresql_connections.json"


def load_connection():
    config = json.loads(CONFIG.read_text(encoding="utf-8"))
    connections = config["connections"]
    name = config.get("default_connection", "hdw")
    c = connections[name]
    password = os.getenv(c.get("password_env", "")) or c.get("password")
    if not password:
        raise SystemExit("database password is not configured in environment or config")
    return psycopg2.connect(
        host=c["host"],
        port=c["port"],
        dbname=c["database"],
        user=c["user"],
        password=password,
        connect_timeout=c.get("connect_timeout", 10),
    )


def main():
    conn = load_connection()
    conn.set_session(readonly=True, autocommit=True)
    with conn.cursor(cursor_factory=RealDictCursor) as cur:
        cur.execute(
            """
            select table_schema, table_name
            from information_schema.tables
            where table_type='BASE TABLE'
              and (
                lower(table_name) like '%onc%'
                or lower(table_name) in (
                  'dws_inp_encounter_d'
                )
              )
            order by table_schema, table_name
            """
        )
        tables = [dict(r) for r in cur.fetchall()]
        interesting = [
            (r["table_schema"], r["table_name"])
            for r in tables
            if r["table_schema"] in {"public", "dws", "ads"}
            or r["table_name"].lower().startswith(("dws_", "ads_", "onc_"))
        ]
        cur.execute(
            """
            select table_schema, table_name, column_name, data_type
            from information_schema.columns
            where lower(table_name) in (
              'onc_qctag_inp_bc','onc_qctag_inp_lc','onc_qctag_inp_hcc',
              'onc_qctag_inp_cc','onc_qctag_inp_gc','onc_qctag_inp_crc',
              'onc_qctag_inp_ec','onc_qctag_inp_tc','onc_qctag_inp_pc',
              'onc_qctag_inp_rc',
              'dws_inp_onc_bc_d','dws_inp_onc_lc_d','dws_inp_onc_hcc_d',
              'dws_inp_onc_cc_d','dws_inp_onc_gc_d','dws_inp_onc_crc_d',
              'dws_inp_onc_ec_d','dws_inp_onc_tc_d','dws_inp_onc_pc_d',
              'dws_inp_onc_rc_d',
              'ads_inp_onc_bc_d','ads_inp_onc_lc_d','ads_inp_onc_hcc_d',
              'ads_inp_onc_cc_d','ads_inp_onc_gc_d','ads_inp_onc_crc_d',
              'ads_inp_onc_ec_d','ads_inp_onc_tc_d','ads_inp_onc_pc_d',
              'ads_inp_onc_rc_d'
            )
            order by table_schema, table_name, ordinal_position
            """
        )
        columns = [dict(r) for r in cur.fetchall()]
    conn.close()
    print(json.dumps({"tables": interesting, "columns_sample": columns[:400]}, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
