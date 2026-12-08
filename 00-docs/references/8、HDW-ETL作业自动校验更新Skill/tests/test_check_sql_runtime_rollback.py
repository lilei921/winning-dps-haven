from __future__ import annotations

import json
import tempfile
import unittest
from pathlib import Path

from scripts.check_hdw_flag_output_samples import connection_password, load_connection_config
from scripts.check_sql_runtime_rollback import apply_database_config, build_parser


class CheckSqlRuntimeRollbackConfigTest(unittest.TestCase):
    def test_loads_postgresql_connection_config(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            config_path = Path(tmp) / "postgresql_connections.json"
            config_path.write_text(
                json.dumps(
                    {
                        "default_connection": "hdw_test",
                        "connections": {
                            "hdw_test": {
                                "host": "10.1.2.3",
                                "port": 15432,
                                "database": "TEST_HDW",
                                "user": "tester",
                                "password_env": "TEST_HDW_PASSWORD",
                                "connect_timeout": 3,
                                "statement_timeout_seconds": 9,
                            }
                        },
                    }
                ),
                encoding="utf-8",
            )

            args = build_parser().parse_args(["--db-config", str(config_path)])
            args = apply_database_config(args)

        self.assertEqual(args.host, "10.1.2.3")
        self.assertEqual(args.port, 15432)
        self.assertEqual(args.database, "TEST_HDW")
        self.assertEqual(args.user, "tester")
        self.assertEqual(args.password_env, "TEST_HDW_PASSWORD")
        self.assertEqual(args.connect_timeout, 3)
        self.assertEqual(args.statement_timeout_seconds, 9)

    def test_loads_plain_password_from_postgresql_connection_config(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            config_path = Path(tmp) / "postgresql_connections.json"
            config_path.write_text(
                json.dumps(
                    {
                        "default_connection": "hdw_test",
                        "connections": {
                            "hdw_test": {
                                "host": "10.1.2.3",
                                "port": 15432,
                                "database": "TEST_HDW",
                                "user": "tester",
                                "password": "secret",
                            }
                        },
                    }
                ),
                encoding="utf-8",
            )

            args = build_parser().parse_args(["--db-config", str(config_path)])
            args = apply_database_config(args)

        self.assertEqual(args.password, "secret")
        self.assertIsNone(args.password_env)

    def test_cli_values_override_postgresql_connection_config(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            config_path = Path(tmp) / "postgresql_connections.json"
            config_path.write_text(
                json.dumps(
                    {
                        "default_connection": "hdw_test",
                        "connections": {
                            "hdw_test": {
                                "host": "10.1.2.3",
                                "port": 15432,
                                "database": "TEST_HDW",
                                "user": "tester",
                                "password_env": "TEST_HDW_PASSWORD",
                            }
                        },
                    }
                ),
                encoding="utf-8",
            )

            args = build_parser().parse_args(
                [
                    "--db-config",
                    str(config_path),
                    "--host",
                    "10.9.9.9",
                    "--port",
                    "25432",
                    "--database",
                    "OVERRIDE_HDW",
                    "--user",
                    "override_user",
                    "--password-env",
                    "OVERRIDE_PASSWORD",
                ]
            )
            args = apply_database_config(args)

        self.assertEqual(args.host, "10.9.9.9")
        self.assertEqual(args.port, 25432)
        self.assertEqual(args.database, "OVERRIDE_HDW")
        self.assertEqual(args.user, "override_user")
        self.assertEqual(args.password_env, "OVERRIDE_PASSWORD")


class HdwFlagOutputSampleConfigTest(unittest.TestCase):
    def test_sample_checker_loads_plain_password_from_postgresql_config(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            config_path = Path(tmp) / "postgresql_connections.json"
            config_path.write_text(
                json.dumps(
                    {
                        "default_connection": "hdw_test",
                        "connections": {
                            "hdw_test": {
                                "host": "10.1.2.3",
                                "database": "TEST_HDW",
                                "user": "tester",
                                "password": "secret",
                            }
                        },
                    }
                ),
                encoding="utf-8",
            )

            config = load_connection_config(config_path, None)

        self.assertEqual(config["host"], "10.1.2.3")
        self.assertEqual(connection_password(config), "secret")


if __name__ == "__main__":
    unittest.main()
