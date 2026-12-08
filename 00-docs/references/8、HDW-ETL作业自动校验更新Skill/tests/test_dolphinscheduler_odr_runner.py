import datetime as dt
import json
import pathlib
import sys
import tempfile
import threading
import time
import unittest


ROOT = pathlib.Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

import dolphinscheduler_odr_runner


class FakeDolphinClient:
    def __init__(self, failures=None):
        self.failures = set(failures or [])
        self.calls = []

    def run_task(self, task_name, parameters):
        self.calls.append((task_name, dict(parameters)))
        status = "failed" if task_name in self.failures else "success"
        return dolphinscheduler_odr_runner.TaskRunResult(
            task_name=task_name,
            task_type="dws" if task_name.startswith("dws_") else "ads",
            status=status,
            instance_id=f"inst-{task_name}",
            message="" if status == "success" else "simulated failure",
        )


class TrackingDolphinClient:
    def __init__(self, dws_tasks):
        self.dws_tasks = set(dws_tasks)
        self.completed_dws = set()
        self.active = {"dws": 0, "ads": 0}
        self.max_active = {"dws": 0, "ads": 0}
        self.phase_violation = False
        self.lock = threading.Lock()

    def run_task(self, task_name, parameters):
        task_type = "dws" if task_name.startswith("dws_") else "ads"
        with self.lock:
            if task_type == "ads" and self.completed_dws != self.dws_tasks:
                self.phase_violation = True
            self.active[task_type] += 1
            self.max_active[task_type] = max(self.max_active[task_type], self.active[task_type])

        time.sleep(0.05)

        with self.lock:
            self.active[task_type] -= 1
            if task_type == "dws":
                self.completed_dws.add(task_name)

        return dolphinscheduler_odr_runner.TaskRunResult(
            task_name=task_name,
            task_type=task_type,
            status="success",
            instance_id=f"inst-{task_name}",
        )


class DolphinSchedulerOdrRunnerTests(unittest.TestCase):
    def make_catalog(self, path: pathlib.Path) -> None:
        path.mkdir(parents=True, exist_ok=True)
        (path / "odr_dws_ads_catalog.profession_index.json").write_text(
            json.dumps(
                {
                    "疼痛专业": {
                        "profession": "疼痛专业",
                        "ads_tables": ["ads_pain_outcome_d", "ads_pain_quality_d"],
                        "dws_tables": ["dws_pain_eval_d", "dws_inp_encounter_d", "dws_dict_dept_d"],
                    }
                },
                ensure_ascii=False,
            ),
            encoding="utf-8",
        )

    def test_default_parameters_use_yesterday_and_flag_zero(self):
        params = dolphinscheduler_odr_runner.build_task_parameters(
            dt_value=None,
            flag_value=None,
            today=dt.date(2026, 6, 15),
        )

        self.assertEqual(params, {"dt": "20260614", "flag": "0"})

    def test_build_task_plan_deduplicates_and_orders_dws_before_ads(self):
        with tempfile.TemporaryDirectory() as tmp:
            catalog_dir = pathlib.Path(tmp)
            self.make_catalog(catalog_dir)

            catalog = dolphinscheduler_odr_runner.load_catalog(catalog_dir)
            plan = dolphinscheduler_odr_runner.build_task_plan(catalog, "疼痛专业")

            self.assertEqual(plan.profession, "疼痛专业")
            self.assertEqual(plan.dws_tasks, ["dws_pain_eval_d", "dws_inp_encounter_d", "dws_dict_dept_d"])
            self.assertEqual(plan.ads_tasks, ["ads_pain_outcome_d", "ads_pain_quality_d"])
            self.assertEqual(
                plan.ordered_tasks,
                ["dws_pain_eval_d", "dws_inp_encounter_d", "dws_dict_dept_d", "ads_pain_outcome_d", "ads_pain_quality_d"],
            )

    def test_execute_task_plan_reports_successes_and_failures_without_duplicates(self):
        plan = dolphinscheduler_odr_runner.TaskPlan(
            profession="疼痛专业",
            dws_tasks=["dws_pain_eval_d", "dws_pain_eval_d", "dws_inp_encounter_d"],
            ads_tasks=["ads_pain_outcome_d"],
        )
        client = FakeDolphinClient(failures={"ads_pain_outcome_d"})

        report = dolphinscheduler_odr_runner.execute_task_plan(
            client,
            plan,
            {"dt": "20260614", "flag": "0"},
        )

        self.assertEqual([call[0] for call in client.calls], ["dws_pain_eval_d", "dws_inp_encounter_d", "ads_pain_outcome_d"])
        self.assertEqual(report.success_tasks, ["dws_pain_eval_d", "dws_inp_encounter_d"])
        self.assertEqual(report.failed_tasks, ["ads_pain_outcome_d"])
        self.assertEqual(client.calls[0][1], {"dt": "20260614", "flag": "0"})

    def test_execute_task_plan_runs_dws_and_ads_in_batches_of_five(self):
        dws_tasks = [f"dws_task_{index}" for index in range(6)]
        ads_tasks = [f"ads_task_{index}" for index in range(6)]
        plan = dolphinscheduler_odr_runner.TaskPlan(
            profession="肿瘤专业",
            dws_tasks=dws_tasks,
            ads_tasks=ads_tasks,
        )
        client = TrackingDolphinClient(dws_tasks)

        report = dolphinscheduler_odr_runner.execute_task_plan(
            client,
            plan,
            {"dt": "20260615", "flag": "0"},
        )

        self.assertEqual(client.max_active["dws"], 5)
        self.assertEqual(client.max_active["ads"], 5)
        self.assertFalse(client.phase_violation)
        self.assertEqual([result.task_name for result in report.results], [*dws_tasks, *ads_tasks])

    def test_start_process_payload_uses_frontend_start_params_object_for_runtime_parameters(self):
        payload = dolphinscheduler_odr_runner.build_start_process_payload(
            config={
                "task_depend_type": "TASK_ONLY",
                "failure_strategy": "CONTINUE",
                "warning_type": "NONE",
                "warning_group_id": 0,
                "exec_type": "START_PROCESS",
                "run_mode": "RUN_MODE_SERIAL",
                "process_instance_priority": "MEDIUM",
                "worker_group": "default",
                "tenant_code": "default",
                "environment_code": -1,
                "expected_parallelism_number": 1,
            },
            process_definition_code="21948631410752",
            task_code="21948631411779",
            parameters={"dt": "20250101", "flag": "0"},
        )

        self.assertEqual(
            payload["startParams"],
            '{"dt":"20250101","flag":"0"}',
        )
        self.assertNotIn("globalParams", payload)


if __name__ == "__main__":
    unittest.main()
