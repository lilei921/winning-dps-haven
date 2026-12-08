from __future__ import annotations

import json
import pathlib
import sys
import tempfile
import unittest


ROOT = pathlib.Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

import hdw_etl_debug_repair


class HdwEtlDebugRepairTests(unittest.TestCase):
    def test_materialize_selected_sql_dir_filters_manifest_and_copies_sql(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            tmp_path = pathlib.Path(tmp)
            source_dir = tmp_path / "source"
            target_dir = tmp_path / "target"
            source_dir.mkdir()
            (source_dir / "A_TRANSFORM.sql").write_text("select 1;", encoding="utf-8")
            (source_dir / "B_TRANSFORM.sql").write_text("select 2;", encoding="utf-8")
            (source_dir / "manifest.json").write_text(
                json.dumps(
                    {
                        "parent": {"id": "parent-1", "jobName": "父作业"},
                        "outDir": str(source_dir),
                        "transforms": [
                            {
                                "transformName": "A_TRANSFORM",
                                "actualJobName": "A_TRANSFORM",
                                "transformId": "child-a",
                                "file": str(source_dir / "A_TRANSFORM.sql"),
                            },
                            {
                                "transformName": "B_TRANSFORM",
                                "actualJobName": "B_TRANSFORM",
                                "transformId": "child-b",
                                "file": str(source_dir / "B_TRANSFORM.sql"),
                            },
                        ],
                    },
                    ensure_ascii=False,
                ),
                encoding="utf-8",
            )

            manifest = hdw_etl_debug_repair.materialize_selected_sql_dir(
                source_dir,
                target_dir,
                ["B_TRANSFORM"],
            )

            self.assertEqual([row["transformName"] for row in manifest["transforms"]], ["B_TRANSFORM"])
            self.assertFalse((target_dir / "A_TRANSFORM.sql").exists())
            self.assertEqual((target_dir / "B_TRANSFORM.sql").read_text(encoding="utf-8"), "select 2;")
            written_manifest = json.loads((target_dir / "manifest.json").read_text(encoding="utf-8"))
            self.assertEqual(written_manifest["sourceOutDir"], str(source_dir))
            self.assertEqual(written_manifest["outDir"], str(target_dir))

    def test_validation_gate_reports_encoding_static_and_runtime_status(self) -> None:
        gate = hdw_etl_debug_repair.validation_gate(
            {"errorCount": 0},
            {
                "results": [
                    {"file": "a.sql", "target_table": "a", "forbidden_patterns": []},
                    {"file": "b.sql", "target_table": "b", "forbidden_patterns": ["SELECT *"]},
                ]
            },
            {"error_count": 1},
        )

        self.assertTrue(gate["encodingPassed"])
        self.assertEqual(gate["staticRiskCount"], 1)
        self.assertTrue(gate["runtimeChecked"])
        self.assertFalse(gate["runtimePassed"])
        self.assertEqual(gate["runtimeErrorCount"], 1)

    def test_build_debug_payload_can_inject_local_sql_without_mutating_job(self) -> None:
        job = {
            "id": "child-1",
            "jobName": "A_TRANSFORM",
            "jobType": "transform",
            "jobExtra": "{}",
            "jsonDetail": json.dumps(
                {"steps": [{"data": {"type": "ExecuteScript", "script": "old sql"}}]},
                ensure_ascii=False,
            ),
        }

        payload = hdw_etl_debug_repair.build_debug_payload(job, "select '正常中文';")

        self.assertEqual(payload["id"], "child-1")
        self.assertEqual(payload["jobType"], "transform")
        self.assertEqual(json.loads(payload["jsonDetail"])["steps"][0]["data"]["script"], "select '正常中文';")
        self.assertEqual(json.loads(job["jsonDetail"])["steps"][0]["data"]["script"], "old sql")


if __name__ == "__main__":
    unittest.main()
