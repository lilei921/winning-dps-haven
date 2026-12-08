import json
import pathlib
import sys
import tempfile
import unittest


ROOT = pathlib.Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

import df_etl_v2_client as v2
import df_export_etl_v2_sql as exporter
import df_update_etl_v2_sql as updater


def make_session(router):
    return v2.V2Session(
        base_url="http://df.example",
        headers={"Authorization": "datafactory@token"},
        org_id="1",
        user_id="tester",
        transport=router,
    )


def ok(data):
    return {"success": True, "errorDetail": None, "data": data}


def fail(message):
    return {"success": False, "errorDetail": {"code": message, "message": message}, "data": None}


TASK_DETAIL = {
    "id": "task-1",
    "taskName": "ONC_QCTAG_INP_LC_60",
    "orgId": "1",
    "taskType": "DF",
    "tableName": "ExecuteScript",
    "stepList": [
        {"id": "step-1", "stepType": "ExecuteScript", "stepName": "ONC_QCTAG_INP_LC_60", "sqlScript": "select 1;\n"},
        {"id": "step-2", "stepType": "TableInput", "stepName": "src", "sqlScript": ""},
    ],
    "hopList": [],
}


class RecordingRouter:
    def __init__(self, responses):
        self.responses = responses
        self.calls = []

    def __call__(self, url, headers, body):
        payload = json.loads(body.decode("utf-8"))
        self.calls.append({"url": url, "payload": payload, "headers": headers})
        for suffix, response in self.responses.items():
            if url.endswith(suffix):
                return response(payload) if callable(response) else response
        raise AssertionError(f"unexpected url: {url}")


class ClientLookupTests(unittest.TestCase):
    def test_get_job_always_sends_org_id(self):
        router = RecordingRouter({"/job/getJobDetail": ok({"id": "job-1", "jobName": "肿瘤专业_60", "tasks": []})})
        session = make_session(router)
        job = v2.get_job(session, "job-1")
        self.assertEqual(job["jobName"], "肿瘤专业_60")
        self.assertEqual(router.calls[0]["payload"], {"id": "job-1", "orgId": "1"})
        self.assertTrue(router.calls[0]["url"].endswith("/dataintegration/api/v1/job/getJobDetail"))

    def test_get_job_surfaces_business_error(self):
        router = RecordingRouter({"/job/getJobDetail": fail("非隶属机构，无操作权限")})
        with self.assertRaises(v2.EtlV2Error) as ctx:
            v2.get_job(make_session(router), "job-1")
        self.assertIn("非隶属机构", str(ctx.exception))

    def test_find_job_by_exact_name_ignores_partial_matches(self):
        jobs = [
            {"id": "1", "jobName": "肿瘤专业_60"},
            {"id": "2", "jobName": "肿瘤专业_60_副本"},
        ]
        router = RecordingRouter(
            {
                "/job/pageEtlJob": ok(jobs),
                "/job/getJobDetail": ok({"id": "1", "jobName": "肿瘤专业_60", "tasks": [{"id": "t1"}]}),
            }
        )
        job = v2.find_job(make_session(router), job_name="肿瘤专业_60")
        self.assertEqual(job["id"], "1")

    def test_find_job_rejects_ambiguous_name(self):
        jobs = [{"id": "1", "jobName": "同名"}, {"id": "2", "jobName": "同名"}]
        router = RecordingRouter({"/job/pageEtlJob": ok(jobs)})
        with self.assertRaises(v2.EtlV2Error):
            v2.find_job(make_session(router), job_name="同名")

    def test_list_jobs_accepts_paged_envelope(self):
        router = RecordingRouter({"/job/pageEtlJob": ok({"records": [{"id": "1"}, {"id": "2"}], "total": 2})})
        self.assertEqual(len(v2.list_jobs(make_session(router))), 2)


class TaskSqlTests(unittest.TestCase):
    def test_only_execute_script_steps_are_exported(self):
        steps = v2.execute_script_steps(TASK_DETAIL)
        self.assertEqual([step["id"] for step in steps], ["step-1"])
        self.assertEqual(v2.script_text_for_steps(TASK_DETAIL), "select 1;\n")

    def test_multiple_scripts_are_joined_with_markers(self):
        detail = {
            "stepList": [
                {"stepType": "ExecuteScript", "stepName": "a", "sqlScript": "select 1;"},
                {"stepType": "ExecuteScript", "stepName": "b", "sqlScript": "select 2;"},
            ]
        }
        text = v2.script_text_for_steps(detail)
        self.assertIn("-- ===== ExecuteScript: a =====", text)
        self.assertIn("select 2;", text)

    def test_apply_sql_only_touches_the_script_step(self):
        payload = v2.apply_sql_to_task(TASK_DETAIL, "select 42;")
        self.assertEqual(payload["stepList"][0]["sqlScript"], "select 42;")
        self.assertEqual(payload["stepList"][1]["sqlScript"], "")
        self.assertEqual(TASK_DETAIL["stepList"][0]["sqlScript"], "select 1;\n")

    def test_apply_sql_rejects_missing_or_multiple_scripts(self):
        with self.assertRaises(v2.EtlV2Error):
            v2.apply_sql_to_task({"taskName": "x", "stepList": [{"stepType": "TableInput"}]}, "sql")
        with self.assertRaises(v2.EtlV2Error):
            v2.apply_sql_to_task(
                {
                    "taskName": "x",
                    "stepList": [
                        {"stepType": "ExecuteScript", "sqlScript": "a"},
                        {"stepType": "ExecuteScript", "sqlScript": "b"},
                    ],
                },
                "sql",
            )


class ExportManifestTests(unittest.TestCase):
    def test_export_writes_legacy_compatible_manifest(self):
        job = {"id": "job-1", "jobName": "肿瘤专业_60", "topicId": "topic-1", "etlType": 4,
               "releaseState": "OFFLINE", "tasks": [{"id": "task-1", "taskName": "ONC_QCTAG_INP_LC_60"}]}
        router = RecordingRouter({"/task/getTaskDetail": ok(TASK_DETAIL)})
        session = make_session(router)
        with tempfile.TemporaryDirectory() as tmp:
            out_dir = pathlib.Path(tmp)
            manifest = exporter.export_job_sql(session, job, out_dir)
            self.assertEqual(manifest["apiStyle"], "etl-v2")
            self.assertEqual(manifest["parent"]["id"], "job-1")
            entry = manifest["transforms"][0]
            for key in ("transformName", "transformId", "taskId", "file", "chars", "empty"):
                self.assertIn(key, entry)
            self.assertEqual(entry["transformName"], "ONC_QCTAG_INP_LC_60")
            self.assertEqual(entry["transformId"], "task-1")
            self.assertFalse(entry["empty"])
            self.assertEqual((out_dir / "ONC_QCTAG_INP_LC_60.sql").read_text(encoding="utf-8"), "select 1;\n")
            self.assertTrue((out_dir / "manifest.json").exists())

    def test_export_skips_tasks_without_script_step(self):
        job = {"id": "job-1", "jobName": "j", "tasks": [{"id": "task-2", "taskName": "no_sql"}]}
        router = RecordingRouter({"/task/getTaskDetail": ok({"id": "task-2", "stepList": []})})
        with tempfile.TemporaryDirectory() as tmp:
            manifest = exporter.export_job_sql(make_session(router), job, pathlib.Path(tmp))
        self.assertEqual(manifest["transforms"], [])
        self.assertEqual(manifest["skipped"][0]["transformName"], "no_sql")


class UpdatePlanTests(unittest.TestCase):
    def build_manifest(self, root: pathlib.Path, sql: str) -> pathlib.Path:
        root.mkdir(parents=True, exist_ok=True)
        (root / "ONC_QCTAG_INP_LC_60.sql").write_text(sql, encoding="utf-8")
        manifest = {
            "apiStyle": "etl-v2",
            "parent": {"id": "job-1", "jobName": "肿瘤专业_60"},
            "transforms": [
                {
                    "order": 1,
                    "transformName": "ONC_QCTAG_INP_LC_60",
                    "transformId": "task-1",
                    "taskId": "task-1",
                    "file": str(root / "ONC_QCTAG_INP_LC_60.sql"),
                }
            ],
        }
        (root / "manifest.json").write_text(json.dumps(manifest, ensure_ascii=False), encoding="utf-8")
        return root

    def test_plan_detects_changed_and_unchanged(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = self.build_manifest(pathlib.Path(tmp) / "export", "select 2;")
            manifest = updater.load_manifest(root)
            router = RecordingRouter({"/task/getTaskDetail": ok(TASK_DETAIL)})
            plan, writable = updater.build_plan(
                make_session(router), manifest["transforms"], root, allow_empty=False
            )
            self.assertEqual(plan["changed"], 1)
            self.assertEqual(plan["tasks"][0]["status"], "changed")
            self.assertEqual(len(writable), 1)
            self.assertEqual(writable[0][1]["stepList"][0]["sqlScript"], "select 2;")

    def test_plan_skips_empty_local_sql_without_allow_empty(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = self.build_manifest(pathlib.Path(tmp) / "export", "")
            manifest = updater.load_manifest(root)
            router = RecordingRouter({"/task/getTaskDetail": ok(TASK_DETAIL)})
            plan, writable = updater.build_plan(
                make_session(router), manifest["transforms"], root, allow_empty=False
            )
            self.assertEqual(plan["changed"], 0)
            self.assertEqual(plan["skipped"][0]["status"], "skipped-empty")
            self.assertEqual(writable, [])

    def test_plan_requires_objective_org_id_payload(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = self.build_manifest(pathlib.Path(tmp) / "export", "select 3;")
            manifest = updater.load_manifest(root)
            router = RecordingRouter({"/task/getTaskDetail": ok(TASK_DETAIL)})
            updater.build_plan(make_session(router), manifest["transforms"], root, allow_empty=False)
            self.assertEqual(router.calls[0]["payload"], {"id": "task-1", "orgId": "1"})


if __name__ == "__main__":
    unittest.main()
