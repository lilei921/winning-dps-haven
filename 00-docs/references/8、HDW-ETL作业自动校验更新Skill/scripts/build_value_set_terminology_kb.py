import argparse
import json
import os
import sys
from collections import defaultdict
from datetime import datetime
from pathlib import Path


def add_local_pg8000_path():
    candidates = [
        Path(r"C:\Users\Administrator\Desktop\新版skill\BI-skills\.tmp_pg8000"),
    ]
    for candidate in candidates:
        if (candidate / "pg8000").exists():
            sys.path.insert(0, str(candidate))
            return str(candidate)
    return None


def load_config(path, connection_name=None):
    config = json.loads(Path(path).read_text(encoding="utf-8"))
    name = connection_name or config.get("default_connection")
    connections = config.get("connections", {})
    if name not in connections:
        raise SystemExit(f"connection not found: {name}")
    return name, connections[name]


def get_password(conn):
    env_name = conn.get("password_env")
    if env_name and os.environ.get(env_name):
        return os.environ[env_name]
    if conn.get("password"):
        return conn["password"]
    raise SystemExit("password not found; add password to config/postgresql_connections.json")


def normalize_record(columns, row):
    return {columns[i]: row[i] for i in range(len(columns))}


def text_key(value):
    if value is None:
        return ""
    return str(value).strip()


def build_index(rows, column):
    index = defaultdict(list)
    for i, row in enumerate(rows):
        value = text_key(row.get(column))
        if value:
            index[value].append(i)
    return dict(index)


def main():
    parser = argparse.ArgumentParser(description="Build local KB from public.value_set.")
    parser.add_argument("--config", default="config/postgresql_connections.json")
    parser.add_argument("--connection")
    parser.add_argument("--output-dir", default="references/value-set-terminology")
    parser.add_argument("--schema", default="public")
    parser.add_argument("--table", default="value_set")
    args = parser.parse_args()

    pg_path = add_local_pg8000_path()
    if not pg_path:
        raise SystemExit("pg8000 dependency not found")

    import pg8000.dbapi  # type: ignore

    connection_name, conn = load_config(args.config, args.connection)
    password = get_password(conn)
    output_dir = Path(args.output_dir)
    output_dir.mkdir(parents=True, exist_ok=True)

    db = pg8000.dbapi.connect(
        host=conn["host"],
        port=int(conn.get("port", 5432)),
        database=conn["database"],
        user=conn["user"],
        password=password,
        timeout=int(conn.get("connect_timeout", 10)),
    )
    try:
        cur = db.cursor()
        statement_timeout = int(conn.get("statement_timeout_seconds", 60)) * 1000
        cur.execute(f"set statement_timeout = {statement_timeout}")

        cur.execute(
            """
            select column_name, data_type, ordinal_position, is_nullable
            from information_schema.columns
            where table_schema = %s and table_name = %s
            order by ordinal_position
            """,
            (args.schema, args.table),
        )
        column_meta = [
            {
                "column_name": row[0],
                "data_type": row[1],
                "ordinal_position": row[2],
                "is_nullable": row[3],
            }
            for row in cur.fetchall()
        ]
        if not column_meta:
            raise SystemExit(f"table not found or no columns: {args.schema}.{args.table}")
        columns = [c["column_name"] for c in column_meta]

        cur.execute(f'select count(*) from "{args.schema}"."{args.table}"')
        row_count = int(cur.fetchone()[0])

        order_candidates = [c for c in ["value_set_code", "value_type", "value_id", "value_desc", "id"] if c in columns]
        order_sql = ""
        if order_candidates:
            order_sql = " order by " + ", ".join(f'"{c}"' for c in order_candidates)
        cur.execute(f'select * from "{args.schema}"."{args.table}"{order_sql}')
        records = [normalize_record(columns, row) for row in cur.fetchall()]
    finally:
        db.close()

    rows_path = output_dir / "value_set.rows.jsonl"
    with rows_path.open("w", encoding="utf-8", newline="\n") as f:
        for record in records:
            f.write(json.dumps(record, ensure_ascii=False, default=str) + "\n")

    available_indexes = {}
    for column in ["value_id", "value_desc", "value_set_code", "value_type", "value_name", "code", "name", "dict_code"]:
        if column in columns:
            index = build_index(records, column)
            index_path = output_dir / f"value_set.by_{column}.json"
            index_path.write_text(json.dumps(index, ensure_ascii=False, indent=2), encoding="utf-8")
            available_indexes[column] = {
                "file": index_path.name,
                "key_count": len(index),
            }

    if "value_id" in columns and "value_desc" in columns:
        pair_index = defaultdict(list)
        for i, row in enumerate(records):
            pair_index[text_key(row.get("value_id"))].append(
                {
                    "row_number": i,
                    "value_desc": row.get("value_desc"),
                    **{c: row.get(c) for c in columns if c not in {"value_id", "value_desc"}},
                }
            )
        pair_path = output_dir / "value_set.value_id_to_desc.json"
        pair_path.write_text(json.dumps(pair_index, ensure_ascii=False, indent=2, default=str), encoding="utf-8")
        available_indexes["value_id_to_desc"] = {
            "file": pair_path.name,
            "key_count": len(pair_index),
        }

    schema_path = output_dir / "value_set.schema.json"
    schema_path.write_text(json.dumps(column_meta, ensure_ascii=False, indent=2), encoding="utf-8")

    metadata = {
        "kb_name": "value-set-terminology",
        "description": "Onsite public.value_set terminology/value dictionary extracted from HDW PostgreSQL.",
        "source": {
            "connection": connection_name,
            "host": conn.get("host"),
            "port": conn.get("port"),
            "database": conn.get("database"),
            "schema": args.schema,
            "table": args.table,
        },
        "generated_at": datetime.now().isoformat(timespec="seconds"),
        "row_count": row_count,
        "fetched_record_count": len(records),
        "columns": columns,
        "indexes": available_indexes,
        "pg8000_path": pg_path,
    }
    (output_dir / "metadata.json").write_text(json.dumps(metadata, ensure_ascii=False, indent=2), encoding="utf-8")

    readme = f"""# public.value_set 术语字典知识库

本知识库来自现场 PostgreSQL 表 `{args.schema}.{args.table}`，用于指标校验、FLAG 口径修复、源系统编码翻译和字典对照确认。

## 文件

- `metadata.json`：抽取来源、行数、字段和索引清单。
- `value_set.schema.json`：数据库字段结构。
- `value_set.rows.jsonl`：逐行完整记录。
- `value_set.by_<字段>.json`：按常用字段建立的倒排索引。
- `value_set.value_id_to_desc.json`：当表中存在 `value_id` 和 `value_desc` 时，按 `value_id` 快速查描述。

## 使用规则

1. 校验 SQL 或修复脚本中遇到编码字段时，优先使用本知识库解释 `value_id -> value_desc`。
2. 如果同一个 `value_id` 对应多条记录，必须结合其他字段限定业务域、字典类型或来源，不得只按 `value_id` 单字段武断解释。
3. 本知识库反映生成时间点的现场字典状态；现场字典变更后需要重新抽取。
4. 交付校验结果时，“依赖的数据字典”可以引用本知识库中的字段和记录作为证据。
"""
    (output_dir / "README.md").write_text(readme, encoding="utf-8")

    print(json.dumps(metadata, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
