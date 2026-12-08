from __future__ import annotations

import importlib.util
import pathlib
import sys
import unittest


ROOT = pathlib.Path(__file__).resolve().parents[1]
SERVER_PATH = ROOT / "web" / "server.py"
SPEC = importlib.util.spec_from_file_location("hdw_etl_web_server", SERVER_PATH)
assert SPEC and SPEC.loader
server = importlib.util.module_from_spec(SPEC)
sys.modules[SPEC.name] = server
SPEC.loader.exec_module(server)


class HdwEtlWebServerTests(unittest.TestCase):
    def test_build_pipeline_command_uses_safe_argument_list(self) -> None:
        command = server.build_pipeline_command(
            {
                "jobId": "504552230138460160",
                "transformNames": "A_TRANSFORM,B_TRANSFORM",
                "profession": "麻醉专业",
                "indicatorCodes": "I001\nI002",
                "dfConfig": "config\\df_login_config.json",
                "dbConfig": "config\\postgresql_connections.json",
                "timestamp": "1970-01-01 00:00:00",
                "skipRuntimeCheck": True,
            }
        )

        self.assertEqual(command[0], server.sys.executable)
        self.assertIn(str(server.PIPELINE_SCRIPT), command)
        self.assertIn("--job-id", command)
        self.assertIn("504552230138460160", command)
        self.assertEqual(command.count("--transform-name"), 2)
        self.assertEqual(command.count("--indicator-code"), 2)
        self.assertIn("--skip-runtime-check", command)
        self.assertNotIn("--execute-update", command)

    def test_build_pipeline_command_requires_source_context(self) -> None:
        with self.assertRaisesRegex(ValueError, "父作业"):
            server.build_pipeline_command({"profession": "麻醉专业"})

    def test_execute_update_requires_repair_dir(self) -> None:
        with self.assertRaisesRegex(ValueError, "修复 SQL 目录"):
            server.build_pipeline_command({"jobId": "1", "executeUpdate": True})

    def test_parse_json_from_log_reads_final_json_object(self) -> None:
        parsed = server.parse_json_from_log('line one\n{"workDir":"runs/x","gate":{"encodingPassed":true}}\n')

        self.assertEqual(parsed["workDir"], "runs/x")
        self.assertTrue(parsed["gate"]["encodingPassed"])


if __name__ == "__main__":
    unittest.main()
