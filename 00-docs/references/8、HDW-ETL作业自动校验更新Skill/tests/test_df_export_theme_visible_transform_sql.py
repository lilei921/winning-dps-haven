import json
import pathlib
import sys
import tempfile
import unittest


ROOT = pathlib.Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

import df_export_theme_visible_transform_sql
import df_export_transform_sql
import df_update_transform_sql


class ExportThemeVisibleTransformSqlTests(unittest.TestCase):
    def test_export_visible_theme_sql_rejects_garbled_execute_script(self):
        parent = {
            "id": "parent-1",
            "jobName": "父流程",
            "jobGroupName": "专业目录",
            "jobGroupId": "group-1",
        }
        child = {"id": "child-1", "jobName": "BAD_TRANSFORM"}
        transform = {
            "id": "child-1",
            "jobName": "BAD_TRANSFORM",
            "jsonDetail": json.dumps(
                {"steps": [{"data": {"type": "ExecuteScript", "script": "select '涓撲笟';"}}]},
                ensure_ascii=False,
            ),
        }

        original_list_parents = df_export_theme_visible_transform_sql.list_frontend_parent_jobs
        original_list_children = df_export_theme_visible_transform_sql.list_visible_child_jobs
        original_get_job = df_export_transform_sql.get_job
        df_export_theme_visible_transform_sql.list_frontend_parent_jobs = lambda _session, theme_name: [parent]
        df_export_theme_visible_transform_sql.list_visible_child_jobs = (
            lambda _session, _parent_id, job_type: [child] if job_type == "transform" else []
        )
        df_export_transform_sql.get_job = lambda _session, _job_id: transform
        try:
            with tempfile.TemporaryDirectory() as tmpdir:
                with self.assertRaisesRegex(df_update_transform_sql.ScriptEncodingError, "garbled Chinese"):
                    df_export_theme_visible_transform_sql.export_visible_theme_sql(
                        object(),
                        theme_name="专科质控",
                        out_dir=pathlib.Path(tmpdir),
                    )
                self.assertFalse(pathlib.Path(tmpdir, "专业目录", "BAD_TRANSFORM.sql").exists())
        finally:
            df_export_theme_visible_transform_sql.list_frontend_parent_jobs = original_list_parents
            df_export_theme_visible_transform_sql.list_visible_child_jobs = original_list_children
            df_export_transform_sql.get_job = original_get_job


if __name__ == "__main__":
    unittest.main()
