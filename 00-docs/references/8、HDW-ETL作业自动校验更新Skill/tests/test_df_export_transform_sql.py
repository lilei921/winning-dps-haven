import json
import pathlib
import sys
import tempfile
import unittest


ROOT = pathlib.Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

import df_export_transform_sql
import df_update_transform_sql


class ExportTransformSqlTests(unittest.TestCase):
    def test_normalize_sql_newlines_collapses_duplicated_windows_endings(self):
        self.assertEqual(
            df_export_transform_sql.normalize_sql_newlines("a\r\nb\r\r\nc\rd\n"),
            "a\nb\nc\nd\n",
        )

    def test_remove_blank_lines_preserves_blanks_inside_literals_and_comments(self):
        text = "\nselect 1;\n\nselect 'a\n\nb';\n\n/* comment\n\nbody */\n\nselect 2;\n"

        cleaned, stats = df_export_transform_sql.remove_blank_lines_outside_sql_literals(text)

        self.assertEqual(cleaned, "select 1;\nselect 'a\n\nb';\n/* comment\n\nbody */\nselect 2;\n")
        self.assertEqual(stats["removedBlankLines"], 4)
        self.assertEqual(stats["protectedBlankLines"], 2)
        self.assertEqual(stats["finalLexicalState"], "normal")

    def test_statement_spacing_ignores_semicolons_inside_literals_and_comments(self):
        text = "select ';' as value;\n-- comment ;\nselect 2; /* ; */\n"

        formatted, stats = df_export_transform_sql.format_sql_statement_spacing(text)

        self.assertEqual(formatted, "select ';' as value;\n\n-- comment ;\nselect 2; /* ; */\n\n")
        self.assertEqual(stats["statementSemicolonCount"], 2)
        self.assertEqual(stats["insertedBlankLines"], 2)
        self.assertEqual(stats["embeddedStatementCount"], 0)
        self.assertEqual(df_export_transform_sql.format_sql_statement_spacing(formatted)[0], formatted)

    def test_extract_subtransforms_uses_canvas_transform_name_and_job_id(self):
        parent_detail = {
            "steps": [
                {"data": {"type": "Start", "name": "开始"}},
                {
                    "label": "转换节点",
                    "data": {
                        "type": "SubTransform",
                        "jobId": "child-1",
                        "jobName": "A_TRANSFORM",
                    },
                },
                {
                    "label": "缺少jobName",
                    "data": {
                        "type": "SubTransform",
                        "jobId": "child-2",
                        "name": "B_TRANSFORM",
                    },
                },
            ]
        }

        self.assertEqual(
            df_export_transform_sql.extract_subtransforms(parent_detail),
            [
                {"order": "2", "jobId": "child-1", "name": "A_TRANSFORM"},
                {"order": "3", "jobId": "child-2", "name": "B_TRANSFORM"},
            ],
        )

    def test_extract_execute_scripts_reads_execute_script_nodes_only(self):
        transform_detail = {
            "steps": [
                {"data": {"type": "TableInput", "script": "ignored"}},
                {"label": "脚本", "data": {"type": "ExecuteScript", "name": "SQL_STEP", "script": "select 1;"}},
                {"data": {"type": "ExecuteScript", "name": "EMPTY_STEP", "script": ""}},
            ]
        }

        scripts = df_export_transform_sql.extract_execute_scripts(transform_detail)

        self.assertEqual(len(scripts), 2)
        self.assertEqual(scripts[0]["stepName"], "SQL_STEP")
        self.assertEqual(scripts[0]["scriptPath"], "jsonDetail.steps[1].data.script")
        self.assertEqual(scripts[0]["script"], "select 1;")
        self.assertEqual(scripts[1]["script"], "")

    def test_script_text_for_file_combines_multiple_execute_scripts(self):
        text = df_export_transform_sql.script_text_for_file(
            [
                {"stepIndex": 0, "stepName": "FIRST", "script": "select 1;"},
                {"stepIndex": 1, "stepName": "SECOND", "script": "select 2;"},
            ]
        )

        self.assertIn("-- ===== ExecuteScript: FIRST =====", text)
        self.assertIn("select 1;", text)
        self.assertIn("-- ===== ExecuteScript: SECOND =====", text)
        self.assertIn("select 2;", text)

    def test_safe_filename_removes_windows_forbidden_characters(self):
        self.assertEqual(
            df_export_transform_sql.safe_filename(' A/B:C*D?"E<>|. '),
            "A_B_C_D__E___",
        )

    def test_export_transform_sql_writes_one_file_per_subtransform_and_manifest(self):
        parent = {
            "id": "parent-1",
            "jobName": "父流程",
            "jobType": "job",
            "jobGroupId": "group-1",
            "jsonDetail": json.dumps(
                {
                    "steps": [
                        {"data": {"type": "SubTransform", "jobId": "child-1", "jobName": "A_TRANSFORM"}},
                        {"data": {"type": "SubTransform", "jobId": "child-2", "jobName": "B_TRANSFORM"}},
                    ]
                },
                ensure_ascii=False,
            ),
        }
        jobs = {
            "child-1": {
                "id": "child-1",
                "jobName": "A_TRANSFORM",
                "jsonDetail": json.dumps(
                    {"steps": [{"data": {"type": "ExecuteScript", "script": "select 1;\r\nselect 2;"}}]}
                ),
            },
            "child-2": {
                "id": "child-2",
                "jobName": "B_TRANSFORM",
                "jsonDetail": json.dumps({"steps": [{"data": {"type": "ExecuteScript", "script": ""}}]}),
            },
        }
        original_get_job = df_export_transform_sql.get_job
        df_export_transform_sql.get_job = lambda _session, job_id: jobs[job_id]
        try:
            with tempfile.TemporaryDirectory() as tmpdir:
                manifest = df_export_transform_sql.export_transform_sql(
                    object(),
                    parent,
                    pathlib.Path(tmpdir),
                )
                sql_path = pathlib.Path(tmpdir, "A_TRANSFORM.sql")
                self.assertEqual(sql_path.read_text(encoding="utf-8"), "select 1;\nselect 2;")
                self.assertEqual(sql_path.read_bytes(), b"select 1;\nselect 2;")
                self.assertEqual(pathlib.Path(tmpdir, "B_TRANSFORM.sql").read_text(encoding="utf-8"), "")
                self.assertTrue(pathlib.Path(tmpdir, "manifest.json").exists())
                self.assertEqual(len(manifest["transforms"]), 2)
                self.assertTrue(manifest["transforms"][1]["empty"])
        finally:
            df_export_transform_sql.get_job = original_get_job

    def test_export_transform_sql_rejects_garbled_execute_script(self):
        parent = {
            "id": "parent-1",
            "jobName": "父流程",
            "jobType": "job",
            "jobGroupId": "group-1",
            "jsonDetail": json.dumps(
                {"steps": [{"data": {"type": "SubTransform", "jobId": "child-1", "jobName": "BAD_TRANSFORM"}}]},
                ensure_ascii=False,
            ),
        }
        jobs = {
            "child-1": {
                "id": "child-1",
                "jobName": "BAD_TRANSFORM",
                "jsonDetail": json.dumps(
                    {"steps": [{"data": {"type": "ExecuteScript", "script": "select '????';"}}]}
                ),
            },
        }
        original_get_job = df_export_transform_sql.get_job
        df_export_transform_sql.get_job = lambda _session, job_id: jobs[job_id]
        try:
            with tempfile.TemporaryDirectory() as tmpdir:
                with self.assertRaisesRegex(df_update_transform_sql.ScriptEncodingError, "repeated question marks"):
                    df_export_transform_sql.export_transform_sql(object(), parent, pathlib.Path(tmpdir))
                self.assertFalse(pathlib.Path(tmpdir, "BAD_TRANSFORM.sql").exists())
        finally:
            df_export_transform_sql.get_job = original_get_job


if __name__ == "__main__":
    unittest.main()
