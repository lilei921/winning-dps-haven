from __future__ import annotations

import json
import os
from pathlib import Path

import psycopg2
from psycopg2.extras import RealDictCursor


ROOT = Path(__file__).resolve().parents[1]
CONFIG = ROOT / "config" / "postgresql_connections.json"


def main() -> None:
    config = json.loads(CONFIG.read_text(encoding="utf-8"))
    conn_cfg = config["connections"][config.get("default_connection", "hdw")]
    password = os.getenv(conn_cfg.get("password_env", "")) or conn_cfg.get("password")
    if not password:
        raise SystemExit("database password is not configured")

    conn = psycopg2.connect(
        host=conn_cfg["host"],
        port=conn_cfg["port"],
        dbname=conn_cfg["database"],
        user=conn_cfg["user"],
        password=password,
        connect_timeout=conn_cfg.get("connect_timeout", 10),
    )
    conn.set_session(readonly=True, autocommit=True)
    with conn.cursor(cursor_factory=RealDictCursor) as cur:
        cur.execute(
            """
            select table_schema, table_name
            from information_schema.tables
            where table_type = 'BASE TABLE'
              and (table_schema like 'ods_%' or table_schema = 'public')
            order by table_schema, table_name
            """
        )
        rows = [dict(row) for row in cur.fetchall()]
    conn.close()
    print(json.dumps({"tables": rows}, ensure_ascii=False))


if __name__ == "__main__":
    main()
