import argparse
import json
import os

import psycopg2
from psycopg2.extras import RealDictCursor


def parse_args():
    parser = argparse.ArgumentParser(description="Read-only PostgreSQL schema inspector")
    parser.add_argument("--schema", action="append", required=True)
    parser.add_argument("--table", action="append", default=[])
    parser.add_argument("--summary-only", action="store_true")
    return parser.parse_args()


def main():
    args = parse_args()
    password = os.environ.get("HDW_INSPECT_PASSWORD")
    if not password:
        raise SystemExit("HDW_INSPECT_PASSWORD is required")

    connection = psycopg2.connect(
        host=os.environ.get("HDW_INSPECT_HOST", "127.0.0.1"),
        port=int(os.environ.get("HDW_INSPECT_PORT", "5432")),
        dbname=os.environ.get("HDW_INSPECT_DATABASE"),
        user=os.environ.get("HDW_INSPECT_USER"),
        password=password,
        connect_timeout=10,
        options="-c default_transaction_read_only=on -c statement_timeout=30000",
    )
    try:
        with connection.cursor(cursor_factory=RealDictCursor) as cursor:
            cursor.execute(
                """
                SELECT n.nspname AS schema_name,
                       COUNT(c.oid) FILTER (WHERE c.relkind IN ('r', 'p', 'v', 'm')) AS relation_count
                FROM pg_namespace n
                LEFT JOIN pg_class c ON c.relnamespace = n.oid
                WHERE n.nspname = ANY(%s)
                GROUP BY n.nspname
                ORDER BY n.nspname
                """,
                (args.schema,),
            )
            summary = list(cursor.fetchall())
            if args.summary_only:
                print(json.dumps({"schemas": summary}, ensure_ascii=False, indent=2, default=str))
                return
            cursor.execute(
                """
                SELECT table_schema, table_name, table_type
                FROM information_schema.tables
                WHERE table_schema = ANY(%s)
                  AND (%s = '{}'::text[] OR lower(table_name) = ANY(%s))
                ORDER BY table_schema, table_name
                """,
                (args.schema, args.table, [value.lower() for value in args.table]),
            )
            tables = list(cursor.fetchall())
            cursor.execute(
                """
                SELECT table_schema, table_name, column_name, ordinal_position,
                       data_type, udt_name, character_maximum_length, is_nullable
                FROM information_schema.columns
                WHERE table_schema = ANY(%s)
                  AND (%s = '{}'::text[] OR lower(table_name) = ANY(%s))
                ORDER BY table_schema, table_name, ordinal_position
                """,
                (args.schema, args.table, [value.lower() for value in args.table]),
            )
            columns = list(cursor.fetchall())
        print(json.dumps({"schemas": summary, "tables": tables, "columns": columns}, ensure_ascii=False, indent=2, default=str))
    finally:
        connection.close()


if __name__ == "__main__":
    main()
