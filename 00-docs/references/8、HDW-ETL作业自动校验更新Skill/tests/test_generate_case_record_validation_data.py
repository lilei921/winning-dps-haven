import unittest

from scripts import generate_case_record_validation_data as mod


class GenerateCaseRecordValidationDataTests(unittest.TestCase):
    def test_hrc_flag_selection_uses_indicator_name(self):
        details = [
            {"来源字段": "IP_ADMIN_FLAG"},
            {"来源字段": "OP_ADMIN_FLAG"},
            {"来源字段": "CODER_FLAG"},
        ]

        self.assertEqual(
            mod.find_atom_flag({"指标名称（caliber_name）": "住院病案管理人员实际工作总月数", "_measure_field": "actual_work_duration"}, details),
            "ip_admin_flag",
        )
        self.assertEqual(
            mod.find_atom_flag({"指标名称（caliber_name）": "门诊病案管理人员实际工作总月数", "_measure_field": "actual_work_duration"}, details),
            "op_admin_flag",
        )
        self.assertEqual(
            mod.find_atom_flag({"指标名称（caliber_name）": "病案编码人员实际工作总月数", "_measure_field": "actual_work_duration"}, details),
            "coder_flag",
        )

    def test_composite_business_standard_labels_only_composite_parts(self):
        records = [
            {
                "indicator_name": "归档病案数",
                "definition_original": "统计归档病案数量。",
                "biz_calculation": "求和",
                "biz_filter_condition": "按出院时间统计",
            },
            {
                "indicator_name": "住院病案管理人员实际工作总月数",
                "definition_original": "统计住院病案管理人员实际工作月数。",
                "biz_calculation": "求和",
                "biz_filter_condition": "住院病案管理人员标志=是",
            },
        ]
        atoms = {
            "HSI03033217_1": {"指标名称（caliber_name）": "归档病案数"},
            "HSI03033218_1": {"指标名称（caliber_name）": "住院病案管理人员实际工作总月数"},
        }

        composite = mod.composite_business_standard(["HSI03033217_1", "HSI03033218_1"], atoms, records, None, "住院病案管理人员月均负担出院患者病历数")
        atomic = mod.business_standard(records[0], "归档病案数")

        self.assertIn("分子：统计归档病案数量。", composite)
        self.assertIn("分母：统计住院病案管理人员实际工作月数。", composite)
        self.assertNotIn("分子", atomic)
        self.assertNotIn("分母", atomic)

    def test_archiv_script_maps_to_insert_target_table(self):
        sources = mod.parse_df_sources(mod.load_ods_table_comments())

        self.assertIn("mahp_qctag_archive", sources)
        self.assertIn("MAHP_QCTAG_ARCHIV_60.sql", sources["mahp_qctag_archive"]["file"])
        self.assertIn("ods_win60.inpatient_encounter", sources["mahp_qctag_archive"]["tables"])
        self.assertIn("mahp_qctag_hrc", sources)

    def test_dependency_dictionary_outputs_only_allowed_chinese_names(self):
        record = {
            "dependent_dicts": "DICT_EXAM;DICT_REPORT",
            "tag_requirement": "TAG:开展细菌培养检查标志 = 是；TAG:病历等级 = 甲级",
        }

        text = mod.catalog_dependency_text(record)

        self.assertIn("标准术语字典", text)
        self.assertIn("检验项目/分子病理项目规则字典", text)
        self.assertIn("住院就诊/出院转归业务字典", text)
        self.assertNotIn("DICT_", text)
        self.assertNotIn("TAG:", text)
        self.assertNotIn("不依赖数据字典", text)

    def test_business_friendly_text_removes_technical_markers(self):
        self.assertEqual(
            mod.business_friendly_text("TAG:住院病案管理人员标志 = 是"),
            "满足住院病案管理人员标志",
        )
        self.assertEqual(
            mod.business_friendly_text("DICT:DICT_EXAM.检验项目 = 细菌培养"),
            "检验项目为细菌培养",
        )

    def test_shared_outpatient_measure_target_when_no_flag_exists(self):
        atom_row = {"指标名称（caliber_name）": "门诊就诊人次v2", "_measure_field": "vis_cnt"}
        details = [
            {"来源表": "DWS_OUTP_VISIT_D", "来源字段": "ENCOUNTER_ID"},
            {"来源表": "ODS_WIN60.OUTPATIENT_ENCOUNTER", "来源字段": "ENCOUNTER_ID"},
        ]

        target = mod.infer_shared_measure_target(
            "HSI03032838_1",
            atom_row,
            details,
            {"outp_qctag_enc"},
            {},
            {"dws_outp_visit_d": "outp_qctag_enc"},
        )

        self.assertEqual(target["table"], "outp_qctag_enc")
        self.assertEqual(target["measure_field"], "encounter_id")
        self.assertEqual(target["query_kind"], "record_count")
        self.assertEqual(target["flag"], "")

    def test_shared_outpatient_measure_does_not_fallback_to_name_only(self):
        atom_row = {"指标名称（caliber_name）": "门诊就诊人次v2", "_measure_field": "vis_cnt"}
        details = [{"来源表": "ODS_WIN60.OUTPATIENT_ENCOUNTER", "来源字段": "ENCOUNTER_ID"}]

        target = mod.infer_shared_measure_target("HSI03032838_1", atom_row, details, {"outp_encounter"}, {}, {})

        self.assertEqual(target, {})

    def test_extract_hdw_table_from_dws_source_sql(self):
        sql = "select A.ENCOUNTER_ID from @HDW_SCHEMA.OUTP_QCTAG_ENC A where A.IS_DEL = 0"

        self.assertEqual(mod.extract_hdw_table_from_sql(sql), "outp_qctag_enc")

    def test_source_evidence_does_not_fallback_to_all_df_sources(self):
        df_sources = {
            "mahp_qctag_archive": {
                "file": "MAHP_QCTAG_ARCHIV_60.sql",
                "tables": ["ods_win60.inpatient_encounter"],
            }
        }

        _, detail_tables, evidence = mod.source_evidence_for_tables(["outp_encounter"], df_sources, ["ods_win60.outpatient_encounter"])

        self.assertIn("ods_win60.outpatient_encounter", detail_tables)
        self.assertNotIn("ods_win60.inpatient_encounter", detail_tables)
        self.assertEqual(evidence, "BI-skills指标四层依赖ODS表清单")


if __name__ == "__main__":
    unittest.main()
