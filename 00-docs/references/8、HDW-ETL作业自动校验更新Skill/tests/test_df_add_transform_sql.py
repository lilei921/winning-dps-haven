import json
import pathlib
import sys
import unittest


ROOT = pathlib.Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

import df_add_transform_sql
import df_update_transform_sql


def parent_job() -> dict:
    return {
        "id": "parent-1",
        "jobName": "PARENT",
        "jobType": "job",
        "jobGroupId": "group-1",
        "jobExtra": "",
        "jsonDetail": json.dumps(
            {
                "ver": "2.02",
                "steps": [
                    {
                        "id": "start-1",
                        "position": {"x": 100, "y": 200},
                        "ports": {"items": [{"group": "right", "id": "start-right"}]},
                        "data": {"type": "Start", "id": "start-1"},
                    },
                    {
                        "id": "end-1",
                        "position": {"x": 700, "y": 200},
                        "ports": {"items": [{"group": "left", "id": "end-left"}]},
                        "data": {"type": "End", "id": "end-1"},
                    },
                    {
                        "id": "sub-1",
                        "label": "OLD_CHILD",
                        "position": {"x": 380, "y": 300},
                        "size": {"width": 160, "height": 36},
                        "ports": {
                            "items": [
                                {"group": "top", "id": "sub-top"},
                                {"group": "right", "id": "sub-right"},
                                {"group": "bottom", "id": "sub-bottom"},
                                {"group": "left", "id": "sub-left"},
                            ]
                        },
                        "data": {
                            "type": "SubTransform",
                            "id": "sub-1",
                            "name": "OLD_CHILD",
                            "jobName": "OLD_CHILD",
                            "jobId": "child-1",
                        },
                    },
                ],
                "hops": [],
            }
        ),
    }


def template_transform() -> dict:
    return {
        "id": "template-1",
        "jobName": "TEMPLATE",
        "jobType": "transform",
        "parentId": "parent-1",
        "jobGroupId": "group-1",
        "jobExtra": "",
        "jsonDetail": json.dumps(
            {
                "ver": "2.02",
                "steps": [
                    {
                        "id": "script-node-1",
                        "label": "执行脚本",
                        "ports": {
                            "items": [
                                {"group": "top", "id": "top-1"},
                                {"group": "right", "id": "right-1"},
                                {"group": "bottom", "id": "bottom-1"},
                                {"group": "left", "id": "left-1"},
                            ]
                        },
                        "data": {
                            "id": "script-node-1",
                            "name": "TEMPLATE_STEP",
                            "code": "ExecuteScript_old",
                            "type": "ExecuteScript",
                            "script": "old sql",
                        },
                    }
                ],
                "hops": [],
            }
        ),
    }


class AddTransformSqlTests(unittest.TestCase):
    def test_build_execute_script_payload_creates_new_transform_from_template(self):
        payload = df_add_transform_sql.build_execute_script_payload(
            template_transform(),
            parent_job(),
            transform_name="dws_aers_main_d",
            sql_text="select '正常中文';",
        )
        detail = json.loads(payload["jsonDetail"])
        node = detail["steps"][0]

        self.assertIsNone(payload["id"])
        self.assertEqual(payload["jobName"], "dws_aers_main_d")
        self.assertEqual(payload["jobType"], "transform")
        self.assertEqual(payload["parentId"], "parent-1")
        self.assertEqual(payload["jobGroupId"], "group-1")
        self.assertEqual(payload["jobExtra"], "{}")
        self.assertNotEqual(node["id"], "script-node-1")
        self.assertEqual(node["data"]["id"], node["id"])
        self.assertEqual(node["data"]["name"], "dws_aers_main_d")
        self.assertEqual(node["data"]["script"], "select '正常中文';")
        self.assertEqual(node["data"]["type"], "ExecuteScript")

    def test_build_execute_script_payload_rejects_mojibake_sql(self):
        with self.assertRaisesRegex(df_update_transform_sql.ScriptEncodingError, "garbled Chinese"):
            df_add_transform_sql.build_execute_script_payload(
                template_transform(),
                parent_job(),
                transform_name="dws_aers_main_d",
                sql_text="select '涓撲笟';",
            )

    def test_build_execute_script_payload_rejects_template_without_single_execute_script(self):
        job = template_transform()
        job["jsonDetail"] = json.dumps({"steps": []})

        with self.assertRaisesRegex(ValueError, "expected exactly one ExecuteScript"):
            df_add_transform_sql.build_execute_script_payload(
                job,
                parent_job(),
                transform_name="dws_aers_main_d",
                sql_text="select 1;",
            )

    def test_build_parent_payload_appends_subtransform_edges(self):
        payload = df_add_transform_sql.build_parent_payload_with_child(
            parent_job(),
            child_id="child-2",
            child_name="dws_aers_main_d",
        )
        detail = json.loads(payload["jsonDetail"])
        child_nodes = [
            step for step in detail["steps"] if (step.get("data") or {}).get("jobName") == "dws_aers_main_d"
        ]

        self.assertEqual(payload["id"], "parent-1")
        self.assertEqual(payload["jobExtra"], "{}")
        self.assertEqual(len(child_nodes), 1)
        self.assertEqual(child_nodes[0]["data"]["jobId"], "child-2")
        self.assertEqual(child_nodes[0]["label"], "dws_aers_main_d")
        self.assertEqual(len(detail["hops"]), 2)

    def test_build_parent_payload_rejects_existing_child_name(self):
        with self.assertRaisesRegex(ValueError, "already contains"):
            df_add_transform_sql.build_parent_payload_with_child(
                parent_job(),
                child_id="child-1",
                child_name="OLD_CHILD",
            )


if __name__ == "__main__":
    unittest.main()
