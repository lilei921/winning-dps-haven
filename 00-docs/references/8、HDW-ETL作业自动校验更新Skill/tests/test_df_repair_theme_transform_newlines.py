import json
import pathlib
import sys
import unittest


ROOT = pathlib.Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

import df_repair_theme_transform_newlines


class RepairThemeTransformNewlinesTests(unittest.TestCase):
    def test_matching_parents_uses_requested_pattern(self):
        parents = [
            {"jobName": "整形美容专业_60"},
            {"jobName": "疼痛专业_5X"},
            {"jobName": "临床检验_60_副本"},
        ]

        self.assertEqual(
            [row["jobName"] for row in df_repair_theme_transform_newlines.matching_parents(parents, "*_60*")],
            ["整形美容专业_60", "临床检验_60_副本"],
        )

    def test_prepare_payload_changes_only_execute_script_text(self):
        job = {
            "id": "child-1",
            "jobName": "TEST_60",
            "jobType": "transform",
            "jobExtra": "",
            "jsonDetail": json.dumps(
                {
                    "steps": [
                        {"data": {"type": "TableInput", "name": "input"}},
                        {"data": {"type": "ExecuteScript", "name": "sql", "script": "select 1;\n\nselect 2;"}},
                    ],
                    "lines": [{"source": "a", "target": "b"}],
                },
                ensure_ascii=False,
            ),
        }

        payload, summary = df_repair_theme_transform_newlines.prepare_transform_payload(job)
        detail = json.loads(payload["jsonDetail"])

        self.assertEqual(detail["steps"][0], {"data": {"type": "TableInput", "name": "input"}})
        self.assertEqual(detail["steps"][1]["data"]["script"], "select 1;\nselect 2;")
        self.assertEqual(detail["lines"], [{"source": "a", "target": "b"}])
        self.assertEqual(summary["removedBlankLines"], 1)

    def test_prepare_payload_applies_statement_spacing_without_changing_nonblank_lines(self):
        job = {
            "id": "child-2",
            "jobName": "TEST_60",
            "jsonDetail": json.dumps(
                {"steps": [{"data": {"type": "ExecuteScript", "script": "select 1;\nselect ';';\n"}}]}
            ),
        }

        payload, summary = df_repair_theme_transform_newlines.prepare_transform_payload(
            job,
            mode="statement-spacing",
        )
        script = json.loads(payload["jsonDetail"])["steps"][0]["data"]["script"]

        self.assertEqual(script, "select 1;\n\nselect ';';\n\n")
        self.assertEqual(summary["insertedBlankLines"], 2)
