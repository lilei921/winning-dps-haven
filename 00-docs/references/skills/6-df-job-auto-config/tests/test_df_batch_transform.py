import copy
import json
import pathlib
import sys
import tempfile
import unittest


ROOT = pathlib.Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

import df_batch_transform


def sample_config():
    return df_batch_transform.BatchConfig.from_dict(
        {
            "parent_id": "parent-1",
            "parent_name": "批量主流程",
            "job_group_id": "group-1",
            "sample_child_id": "sample-child",
            "sample_parent_id": "sample-parent",
            "source_db": {
                "clusterId": "1",
                "dbId": "source-db",
                "dbName": "SRC_DB",
                "dbType": "sqlserver",
                "schema": "dbo",
                "schemaId": "dbo",
                "port": 1433,
                "ip": "10.0.0.1",
            },
            "target_db": {
                "clusterId": "1",
                "dbId": "target-db",
                "dbName": "TGT_DB",
                "dbType": "greenplum",
                "schema": "ods",
                "schemaId": "ods",
                "port": 5432,
                "ip": "10.0.0.2",
            },
            "tables": ["SRC_TABLE"],
        }
    )


def sample_child_detail():
    return {
        "ver": "2.02",
        "steps": [
            {
                "id": "input-old",
                "label": "库表输入",
                "position": {"x": 1, "y": 2},
                "shape": "custom-input",
                "ports": {
                    "items": [
                        {"group": "top", "id": "in-top"},
                        {"group": "right", "id": "in-right"},
                        {"group": "bottom", "id": "in-bottom"},
                        {"group": "left", "id": "in-left"},
                    ]
                },
                "data": {"id": "input-old", "name": "库表输入", "type": "TableInput"},
            },
            {
                "id": "output-old",
                "label": "库表输出",
                "position": {"x": 3, "y": 4},
                "shape": "custom-input",
                "ports": {
                    "items": [
                        {"group": "top", "id": "out-top"},
                        {"group": "right", "id": "out-right"},
                        {"group": "bottom", "id": "out-bottom"},
                        {"group": "left", "id": "out-left"},
                    ]
                },
                "data": {"id": "output-old", "name": "库表输出", "type": "TableOutput"},
            },
        ],
        "hops": [],
    }


def sample_parent_detail():
    return {
        "ver": "2.02",
        "steps": [
            {
                "id": "start-1",
                "label": "开始",
                "position": {"x": 100, "y": 240},
                "ports": {
                    "items": [
                        {"group": "right", "id": "start-right"},
                        {"group": "left", "id": "start-left"},
                    ]
                },
                "data": {"id": "start-1", "name": "开始", "type": "Start"},
            },
            {
                "id": "sub-existing",
                "label": "转换",
                "position": {"x": 380, "y": 240},
                "ports": {
                    "items": [
                        {"group": "right", "id": "sub-right"},
                        {"group": "left", "id": "sub-left"},
                    ]
                },
                "data": {
                    "id": "sub-existing",
                    "name": "EXISTING定时同步",
                    "type": "SubTransform",
                    "jobId": "existing-id",
                    "jobName": "EXISTING定时同步",
                    "jobType": "transform",
                    "steps": [
                        {"data": {"type": "TableInput", "name": "TableInput"}},
                        {"data": {"type": "TableOutput", "name": "TableOutput"}},
                    ],
                },
            },
            {
                "id": "end-1",
                "label": "结束",
                "position": {"x": 660, "y": 240},
                "ports": {
                    "items": [
                        {"group": "right", "id": "end-right"},
                        {"group": "left", "id": "end-left"},
                    ]
                },
                "data": {"id": "end-1", "name": "结束", "type": "End"},
            },
        ],
        "hops": [
            {
                "id": "old-hop-1",
                "source": {"cell": "start-1", "port": "start-right"},
                "target": {"cell": "sub-existing", "port": "sub-left"},
            },
            {
                "id": "old-hop-2",
                "source": {"cell": "sub-existing", "port": "sub-right"},
                "target": {"cell": "end-1", "port": "end-left"},
            },
        ],
    }


class BatchTransformTests(unittest.TestCase):
    def test_build_child_payload_maps_same_name_fields_and_leaves_whitelist_unmapped(self):
        config = sample_config()
        source_columns = [
            {"columnName": "ID", "columnType": "VARCHAR", "columnTypeFlink": "STRING", "pk": True},
            {"columnName": "UPDATED_AT", "columnType": "TIMESTAMP", "columnTypeFlink": "TIMESTAMP(0)"},
        ]
        target_columns = [
            {"columnName": "id", "columnType": "VARCHAR", "columnTypeFlink": "STRING", "pk": True},
            {"columnName": "updated_at", "columnType": "TIMESTAMP", "columnTypeFlink": "TIMESTAMP(0)"},
            {"columnName": "lake_modified_at", "columnType": "TIMESTAMP", "columnTypeFlink": "TIMESTAMP(0)"},
            {"columnName": "lake_del_flag", "columnType": "INTEGER", "columnTypeFlink": "INT"},
        ]

        payload = df_batch_transform.build_child_payload(
            table="SRC_TABLE",
            source_columns=source_columns,
            target_columns=target_columns,
            config=config,
            sample_detail=sample_child_detail(),
        )
        detail = json.loads(payload["jsonDetail"])
        input_data = detail["steps"][0]["data"]
        output_data = detail["steps"][1]["data"]

        self.assertEqual(payload["jobName"], "SRC_TABLE定时同步")
        self.assertEqual(payload["parentId"], "parent-1")
        self.assertEqual(input_data["dbName"], "SRC_DB")
        self.assertEqual(input_data["tableCode"], "SRC_TABLE")
        self.assertEqual(output_data["tableCode"], "src_table")
        self.assertEqual(output_data["operateType"], "merge")
        self.assertEqual(len(output_data["mapping"]), 4)
        self.assertEqual(
            output_data["mapping"][0]["source"]["select"],
            "SRC_TABLE.ID",
        )
        self.assertEqual(
            [
                row["target"]["columnName"]
                for row in output_data["mapping"]
                if not row.get("source", {}).get("columnName")
            ],
            ["lake_modified_at", "lake_del_flag"],
        )

    def test_build_child_payload_can_add_incremental_where_using_db_last_update_date(self):
        config = df_batch_transform.BatchConfig.from_dict(
            {
                **sample_config().__dict__,
                "incremental_where_enabled": True,
                "incremental_time_field_candidates": ["db_last_update_date"],
            }
        )
        source_columns = [
            {"columnName": "ID", "columnType": "VARCHAR", "columnTypeFlink": "STRING", "pk": True},
            {"columnName": "DB_LAST_UPDATE_DATE", "columnType": "TIMESTAMP", "columnTypeFlink": "TIMESTAMP(0)"},
        ]
        target_columns = [
            {"columnName": "id", "columnType": "VARCHAR", "columnTypeFlink": "STRING", "pk": True},
            {
                "columnName": "db_last_update_date",
                "columnType": "TIMESTAMP",
                "columnTypeFlink": "TIMESTAMP(0)",
            },
        ]

        payload = df_batch_transform.build_child_payload(
            table="SRC_TABLE",
            source_columns=source_columns,
            target_columns=target_columns,
            config=config,
            sample_detail=sample_child_detail(),
        )

        input_data = json.loads(payload["jsonDetail"])["steps"][0]["data"]
        self.assertEqual(
            input_data["whereString"],
            "binary_time(SRC_TABLE.DB_LAST_UPDATE_DATE) BETWEEN ${lowerbound} \nAND ${upperbound}",
        )

    def test_build_child_payload_clears_template_where_when_incremental_disabled(self):
        config = sample_config()
        template_detail = sample_child_detail()
        template_detail["steps"][0]["data"][
            "whereString"
        ] = "binary_time(OLD_ALIAS.old_field) BETWEEN ${lowerbound} \nAND ${upperbound}"

        payload = df_batch_transform.build_child_payload(
            table="SRC_TABLE",
            source_columns=[
                {"columnName": "ID", "columnType": "VARCHAR", "columnTypeFlink": "STRING", "pk": True},
            ],
            target_columns=[
                {"columnName": "id", "columnType": "VARCHAR", "columnTypeFlink": "STRING", "pk": True},
            ],
            config=config,
            sample_detail=template_detail,
        )

        input_data = json.loads(payload["jsonDetail"])["steps"][0]["data"]
        self.assertNotIn("whereString", input_data)

    def test_existing_incremental_uses_table_input_alias_and_source_field_case(self):
        with tempfile.TemporaryDirectory() as tmp_dir:
            detail = {
                "steps": [
                    {
                        "data": {
                            "type": "TableInput",
                            "tableName": "REAL_TABLE",
                            "asName": "REAL_ALIAS",
                            "columns": [{"columnName": "MODIFIED_AT"}],
                        }
                    }
                ]
            }
            child = {
                "success": True,
                "data": {
                    "id": "child-1",
                    "jobName": "REAL_TABLE定时同步",
                    "jsonDetail": json.dumps(detail, ensure_ascii=False),
                },
            }
            pathlib.Path(tmp_dir, "child_child-1.json").write_text(
                json.dumps(child, ensure_ascii=False),
                encoding="utf-8",
            )
            config = df_batch_transform.ExistingIncrementalConfig.from_dict(
                {
                    "parent_id": "parent-1",
                    "out_dir": tmp_dir,
                    "incremental_time_field_candidates": ["modified_at"],
                }
            )

            plan = df_batch_transform.build_existing_incremental_plan(config)

        self.assertEqual(
            plan["update"][0]["expectedWhereString"],
            "binary_time(REAL_ALIAS.MODIFIED_AT) BETWEEN ${lowerbound} \nAND ${upperbound}",
        )

    def test_build_child_payload_can_force_incremental_where_after_confirmation(self):
        config = df_batch_transform.BatchConfig.from_dict(
            {
                **sample_config().__dict__,
                "incremental_where_enabled": True,
                "incremental_time_field_candidates": ["db_last_update_date"],
                "force_incremental_time_field": "timetemp",
                "force_incremental_time_field_confirmed": True,
            }
        )
        source_columns = [
            {"columnName": "ID", "columnType": "VARCHAR", "columnTypeFlink": "STRING", "pk": True},
        ]
        target_columns = [
            {"columnName": "id", "columnType": "VARCHAR", "columnTypeFlink": "STRING", "pk": True},
        ]

        payload = df_batch_transform.build_child_payload(
            table="SRC_TABLE",
            source_columns=source_columns,
            target_columns=target_columns,
            config=config,
            sample_detail=sample_child_detail(),
        )

        input_data = json.loads(payload["jsonDetail"])["steps"][0]["data"]
        self.assertEqual(
            input_data["whereString"],
            "binary_time(SRC_TABLE.timetemp) BETWEEN ${lowerbound} \nAND ${upperbound}",
        )

    def test_force_incremental_where_requires_confirmation(self):
        with self.assertRaisesRegex(ValueError, "force_incremental_time_field_confirmed=true"):
            df_batch_transform.ExistingIncrementalConfig.from_dict(
                {
                    "parent_id": "parent-1",
                    "force_incremental_time_field": "timetemp",
                }
            )

    def test_select_incremental_time_field_includes_db_last_update_date_candidate(self):
        self.assertEqual(
            df_batch_transform.select_incremental_time_field(
                [{"columnName": "DB_LAST_UPDATE_DATE"}],
                df_batch_transform.DEFAULT_INCREMENTAL_TIME_FIELD_CANDIDATES,
            ),
            "DB_LAST_UPDATE_DATE",
        )

    def test_select_incremental_time_field_includes_modified_time_candidate(self):
        self.assertEqual(
            df_batch_transform.select_incremental_time_field(
                [{"columnName": "MODIFIED_TIME"}],
                df_batch_transform.DEFAULT_INCREMENTAL_TIME_FIELD_CANDIDATES,
            ),
            "MODIFIED_TIME",
        )

    def test_select_incremental_time_field_includes_modified_at_candidate(self):
        self.assertEqual(
            df_batch_transform.select_incremental_time_field(
                [{"columnName": "MODIFIED_AT"}],
                df_batch_transform.DEFAULT_INCREMENTAL_TIME_FIELD_CANDIDATES,
            ),
            "MODIFIED_AT",
        )

    def test_select_incremental_time_field_includes_timetemp_candidate(self):
        self.assertEqual(
            df_batch_transform.select_incremental_time_field(
                [{"columnName": "timetemp"}],
                df_batch_transform.DEFAULT_INCREMENTAL_TIME_FIELD_CANDIDATES,
            ),
            "timetemp",
        )

    def test_validate_metadata_summary_rejects_unexpected_unmapped_target(self):
        config = sample_config()
        summary = [
            {
                "table": "SRC_TABLE",
                "sourceSuccess": True,
                "targetSuccess": True,
                "sourceColumns": 1,
                "targetColumns": 2,
                "unmappedTargetColumns": ["unexpected_col"],
                "baseTransformHasTable": True,
            }
        ]

        with self.assertRaisesRegex(ValueError, "unexpected_col"):
            df_batch_transform.validate_metadata_summary(summary, config)

    def test_db_summary_exposes_source_and_target_identity_for_confirmation(self):
        config = sample_config()

        self.assertEqual(
            df_batch_transform.db_summary(config.source_db),
            {
                "dbName": "SRC_DB",
                "dbId": "source-db",
                "dbType": "sqlserver",
                "schema": "dbo",
                "schemaId": "dbo",
                "ip": "10.0.0.1",
                "port": 1433,
                "clusterId": "1",
            },
        )

    def test_summarize_job_group_theme_exposes_theme_and_group_for_confirmation(self):
        tree_response = {
            "success": True,
            "data": [
                {
                    "id": "theme-1",
                    "themeName": "ODS",
                    "dfDiJobGroupList": [
                        {"id": "group-1", "jobGroupName": "ODS定时同步"},
                    ],
                }
            ],
        }

        self.assertEqual(
            df_batch_transform.summarize_job_group_theme(tree_response, "group-1"),
            {
                "found": True,
                "themeId": "theme-1",
                "themeName": "ODS",
                "jobGroupId": "group-1",
                "jobGroupName": "ODS定时同步",
            },
        )

    def test_append_children_to_parent_detail_adds_subtransform_nodes_and_edges(self):
        config = sample_config()
        parent_detail = sample_parent_detail()
        saved_children = [
            {"table": "SRC_TABLE", "jobName": "SRC_TABLE定时同步", "jobId": "child-1"},
            {"table": "SECOND_TABLE", "jobName": "SECOND_TABLE定时同步", "jobId": "child-2"},
        ]

        updated = df_batch_transform.append_children_to_parent_detail(
            parent_detail=copy.deepcopy(parent_detail),
            saved_children=saved_children,
            config=config,
        )
        sub_names = [
            step["data"]["jobName"]
            for step in updated["steps"]
            if step.get("data", {}).get("type") == "SubTransform"
        ]

        self.assertEqual(
            sub_names,
            ["EXISTING定时同步", "SRC_TABLE定时同步", "SECOND_TABLE定时同步"],
        )
        self.assertEqual(len(updated["steps"]), 5)
        self.assertEqual(len(updated["hops"]), 6)
        self.assertEqual(
            {hop["source"]["cell"] for hop in updated["hops"][-4::2]},
            {"start-1"},
        )
        self.assertEqual(
            {hop["target"]["cell"] for hop in updated["hops"][-3::2]},
            {"end-1"},
        )

    def test_append_children_to_parent_detail_skips_existing_child_name(self):
        config = sample_config()
        parent_detail = sample_parent_detail()
        saved_children = [
            {"table": "EXISTING", "jobName": "EXISTING定时同步", "jobId": "existing-id"},
        ]

        updated = df_batch_transform.append_children_to_parent_detail(
            parent_detail=copy.deepcopy(parent_detail),
            saved_children=saved_children,
            config=config,
        )

        self.assertEqual(len(updated["steps"]), 3)
        self.assertEqual(len(updated["hops"]), 2)

    def test_build_parent_skeleton_payload_uses_fresh_start_and_end_from_template(self):
        config = sample_config()

        payload = df_batch_transform.build_parent_skeleton_payload(
            config=config,
            sample_parent_detail=sample_parent_detail(),
        )
        detail = json.loads(payload["jsonDetail"])

        self.assertIsNone(payload["id"])
        self.assertEqual(payload["jobName"], "批量主流程")
        self.assertEqual(payload["jobType"], "job")
        self.assertEqual([step["data"]["type"] for step in detail["steps"]], ["Start", "End"])
        self.assertEqual(detail["hops"], [])
        self.assertNotEqual(detail["steps"][0]["id"], "start-1")
        self.assertNotEqual(detail["steps"][1]["id"], "end-1")

    def test_append_children_to_empty_parent_uses_template_parent_subtransform(self):
        config = sample_config()
        parent_detail = sample_parent_detail()
        parent_detail["steps"] = [
            step
            for step in parent_detail["steps"]
            if step.get("data", {}).get("type") in {"Start", "End"}
        ]
        parent_detail["hops"] = []
        saved_children = [
            {"table": "SRC_TABLE", "jobName": "SRC_TABLE定时同步", "jobId": "child-1"},
        ]

        updated = df_batch_transform.append_children_to_parent_detail(
            parent_detail=copy.deepcopy(parent_detail),
            saved_children=saved_children,
            config=config,
            template_parent_detail=sample_parent_detail(),
        )

        self.assertEqual(len(updated["steps"]), 3)
        self.assertEqual(len(updated["hops"]), 2)
        self.assertEqual(updated["steps"][1]["data"]["jobName"], "SRC_TABLE定时同步")


if __name__ == "__main__":
    unittest.main()
