import json
import pathlib
import sys
import tempfile
import unittest


ROOT = pathlib.Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

import df_update_transform_sql


def transform_job(script: str = "old sql") -> dict:
    return {
        "id": "child-1",
        "jobName": "A_TRANSFORM",
        "jobType": "transform",
        "jobExtra": "",
        "jsonDetail": json.dumps(
            {
                "steps": [
                    {"data": {"type": "TableInput", "script": "ignored"}},
                    {"data": {"type": "ExecuteScript", "name": "SCRIPT", "script": script}},
                ]
            },
            ensure_ascii=False,
        ),
    }


class UpdateTransformSqlTests(unittest.TestCase):
    def test_timestamped_dir_uses_parent_name_suffix_and_stamp(self):
        path = df_update_transform_sql.timestamped_dir(
            pathlib.Path("runs"),
            "麻醉专业质控_副本",
            "sql_backup",
            "20260612_203359",
        )

        self.assertEqual(
            path,
            pathlib.Path("runs") / "麻醉专业质控_副本_sql_backup_20260612_203359",
        )

    def test_build_transform_payload_updates_single_execute_script_only(self):
        payload, summary = df_update_transform_sql.build_transform_payload(
            transform_job("old sql"),
            "select '正常中文';",
        )
        detail = json.loads(payload["jsonDetail"])

        self.assertEqual(payload["id"], "child-1")
        self.assertEqual(payload["jobName"], "A_TRANSFORM")
        self.assertEqual(payload["jobExtra"], "{}")
        self.assertEqual(detail["steps"][0]["data"]["script"], "ignored")
        self.assertEqual(detail["steps"][1]["data"]["script"], "select '正常中文';")
        self.assertEqual(summary["oldChars"], 7)
        self.assertEqual(summary["newChars"], 14)
        self.assertTrue(summary["changed"])
        self.assertEqual(summary["scriptPath"], "jsonDetail.steps[1].data.script")

    def test_build_transform_payload_rejects_mojibake_sql(self):
        with self.assertRaisesRegex(df_update_transform_sql.ScriptEncodingError, "garbled Chinese"):
            df_update_transform_sql.build_transform_payload(
                transform_job("old sql"),
                "select '娴嬭瘯';",
            )

    def test_build_transform_payload_rejects_replacement_character_sql(self):
        with self.assertRaisesRegex(df_update_transform_sql.ScriptEncodingError, "replacement character"):
            df_update_transform_sql.build_transform_payload(
                transform_job("old sql"),
                "select '中文�';",
            )

    def test_build_transform_payload_rejects_missing_execute_script(self):
        job = transform_job("old sql")
        job["jsonDetail"] = json.dumps({"steps": [{"data": {"type": "TableInput"}}]})

        with self.assertRaisesRegex(ValueError, "expected exactly one ExecuteScript"):
            df_update_transform_sql.build_transform_payload(job, "new sql")

    def test_build_transform_payload_rejects_multiple_execute_scripts(self):
        job = transform_job("old sql")
        job["jsonDetail"] = json.dumps(
            {
                "steps": [
                    {"data": {"type": "ExecuteScript", "script": "one"}},
                    {"data": {"type": "ExecuteScript", "script": "two"}},
                ]
            }
        )

        with self.assertRaisesRegex(ValueError, "expected exactly one ExecuteScript"):
            df_update_transform_sql.build_transform_payload(job, "new sql")

    def test_local_sql_files_match_manifest_transform_names(self):
        manifest = {
            "transforms": [
                {"transformName": "A_TRANSFORM", "transformId": "child-1"},
                {"transformName": "B_TRANSFORM", "transformId": "child-2"},
            ]
        }
        sql_files = {
            "A_TRANSFORM": pathlib.Path("A_TRANSFORM.sql"),
            "B_TRANSFORM": pathlib.Path("B_TRANSFORM.sql"),
        }

        self.assertEqual(
            df_update_transform_sql.match_sql_files(manifest, sql_files),
            [
                {"transformName": "A_TRANSFORM", "transformId": "child-1", "sqlFile": pathlib.Path("A_TRANSFORM.sql")},
                {"transformName": "B_TRANSFORM", "transformId": "child-2", "sqlFile": pathlib.Path("B_TRANSFORM.sql")},
            ],
        )

    def test_local_sql_files_fall_back_to_actual_job_name(self):
        manifest = {
            "transforms": [
                {
                    "transformName": "A_TRANSFORM_OLD",
                    "actualJobName": "A_TRANSFORM_NEW",
                    "transformId": "child-1",
                }
            ]
        }
        sql_files = {"A_TRANSFORM_NEW": pathlib.Path("A_TRANSFORM_NEW.sql")}

        self.assertEqual(
            df_update_transform_sql.match_sql_files(manifest, sql_files),
            [
                {
                    "transformName": "A_TRANSFORM_OLD",
                    "transformId": "child-1",
                    "sqlFile": pathlib.Path("A_TRANSFORM_NEW.sql"),
                }
            ],
        )

    def test_local_sql_files_report_missing_manifest_entry(self):
        manifest = {"transforms": [{"transformName": "A_TRANSFORM", "transformId": "child-1"}]}

        with self.assertRaisesRegex(ValueError, "sql file not found"):
            df_update_transform_sql.match_sql_files(manifest, {})

    def test_filter_manifest_transforms_keeps_only_requested_names(self):
        manifest = {
            "parent": {"id": "parent-1"},
            "transforms": [
                {"transformName": "A_TRANSFORM", "transformId": "child-1"},
                {"transformName": "B_TRANSFORM", "transformId": "child-2"},
            ],
        }

        filtered = df_update_transform_sql.filter_manifest_transforms(manifest, ["B_TRANSFORM"])

        self.assertEqual(filtered["parent"], {"id": "parent-1"})
        self.assertEqual(filtered["transforms"], [{"transformName": "B_TRANSFORM", "transformId": "child-2"}])

    def test_filter_manifest_transforms_reports_unknown_name(self):
        manifest = {"transforms": [{"transformName": "A_TRANSFORM", "transformId": "child-1"}]}

        with self.assertRaisesRegex(ValueError, "transform name not found"):
            df_update_transform_sql.filter_manifest_transforms(manifest, ["MISSING_TRANSFORM"])

    def test_read_sql_text_accepts_gb18030_edited_file(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = pathlib.Path(tmp) / "DICT_SURG_OPERATION_MAHP.sql"
            path.write_bytes("测试cs".encode("gb18030"))

            self.assertEqual(df_update_transform_sql.read_sql_text(path), "测试cs")

    def test_read_sql_text_normalizes_duplicated_windows_endings(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = pathlib.Path(tmp) / "duplicated-newlines.sql"
            path.write_bytes(b"select 1;\r\r\nselect 2;\r\n")

            self.assertEqual(df_update_transform_sql.read_sql_text(path), "select 1;\nselect 2;\n")
 
    def test_read_json_accepts_utf8_bom_file(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = pathlib.Path(tmp) / "manifest.json"
            path.write_bytes(b"\xef\xbb\xbf" + json.dumps({"parent": {"id": "parent-1"}}).encode("utf-8"))

            self.assertEqual(df_update_transform_sql.read_json(path), {"parent": {"id": "parent-1"}})


if __name__ == "__main__":
    unittest.main()
