import csv
import json
import tempfile
import unittest
from pathlib import Path

from tools import prepare_all_profession_validation_output as mod


class PrepareAllProfessionValidationOutputTests(unittest.TestCase):
    def test_catalog_business_rule_uses_profession_indicator_catalog_caliber(self):
        row = mod.catalog_row_to_output(
            {
                "profession": "感染性疾病专业",
                "source_file": r"D:\archive\感染性疾病_G01\指标清单_V1.2.csv",
                "source_row": 18,
                "indicator_code": "RATE_INF_READM_31D",
                "indicator_name": "出院后31天非预期再住院率",
                "indicator_type": "复合指标",
                "definition_original": "出院后0-31天非预期再住院患者人次占同期出院患者总人次的比例。",
                "formula_original": "出院后31天非预期再住院率 = 出院后0-31天非预期再住院患者人次 / 同期出院患者总人次(除死亡患者外) ×100%",
                "explanation_original": "再入院那次住院本身不直接进分子，而是让前一次出院进入分子。",
                "biz_calculation": "出院后0-31天非预期再住院患者人次 / 同期出院患者总人次(除死亡患者外) ×100%",
                "biz_filter_condition": "排除离院方式为死亡的病例(病案首页离院方式=5)。",
                "tag_requirement": "非预期再住院标志 | 前一次出院后0-31天内发生非计划再入院 | readmit_unplanned_flag='Y'",
            },
            mod.HEADERS,
        )

        self.assertEqual(row["指标类型"], "复合指标")
        self.assertIn("指标清单依据：感染性疾病专业", row["业务规范"])
        self.assertIn("指标清单_V1.2.csv第18行", row["业务规范"])
        self.assertIn("分子规则：", row["业务规范"])
        self.assertIn("出院后0-31天非预期再住院患者人次", row["业务规范"])
        self.assertIn("分母规则：", row["业务规范"])
        self.assertIn("同期出院患者总人次(除死亡患者外)", row["业务规范"])
        self.assertIn("排除离院方式为死亡", row["业务规范"])

    def test_preserves_original_indicator_code_when_canvas_evidence_is_missing(self):
        row = mod.catalog_row_to_output(
            {
                "profession": "临床检验",
                "indicator_code": "RATE_LAB_SPT_COL_SPEC_DCNT_REJ",
                "indicator_name": "标本拒收率",
                "indicator_type": "派生指标",
            },
            mod.HEADERS,
        )

        enriched = mod.apply_bi_evidence_to_output(row, {}, mod.HEADERS)

        self.assertEqual(enriched["指标编码"], "RATE_LAB_SPT_COL_SPEC_DCNT_REJ")
        self.assertIn("缺少画布解析证据", enriched["校验修复结果"])

    def test_source_system_uses_actual_ods_system_when_catalog_has_no_source(self):
        row = mod.catalog_row_to_output(
            {
                "profession": "感染性疾病专业",
                "indicator_code": "HSI0001_1",
                "indicator_name": "流感出院人次",
                "indicator_type": "原子指标",
            },
            mod.HEADERS,
        )

        self.assertNotIn("指标清单未提供源系统/源主题表", row["数据来源系统"])

        enriched = mod.apply_bi_evidence_to_output(
            row,
            {
                "indicator_code": "HSI0001_1",
                "indicator_name": "流感出院人次",
                "ods_tables": ["ods_win60.inpatient_encounter"],
                "hdw_tables": ["INF_QCTAG_INP_ENC"],
                "source_fields": ["ods_win60.inpatient_encounter.discharged_at|SELECT字段"],
            },
            mod.HEADERS,
        )

        self.assertEqual(enriched["数据来源系统"], "卫宁医院信息系统WIN60")

    def test_resolves_canvas_code_by_indicator_name_when_original_code_differs(self):
        evidence = {
            "HSI03031555_1": {
                "indicator_code": "HSI03031555_1",
                "indicator_name": "检验标本类型错误率",
                "canvas": {"name": "检验标本类型错误率"},
                "profession_key": "临床检验专业医疗质量控制指标11_202604.21新",
            }
        }
        name_index = mod.build_bi_evidence_name_index(evidence)
        row = {
            "专业": "临床检验",
            "指标编码": "RATE_LAB_SPT_COL_SPEC_DCNT_TYPE_ERR",
            "指标名称": "标本类型错误率",
            "发文指标名称": "标本类型错误率",
        }

        resolved = mod.resolve_bi_evidence_for_row(row, evidence, name_index)

        self.assertEqual(resolved["indicator_code"], "HSI03031555_1")

    def test_resolves_clinical_lab_canvas_code_with_inserted_domain_words(self):
        evidence = {
            "HSI03031553_1": {
                "indicator_code": "HSI03031553_1",
                "indicator_name": "类型不符合要求的检验标本数",
                "canvas": {"name": "类型不符合要求的检验标本数"},
                "profession_key": "临床检验专业医疗质量控制指标11_202604.21新",
            },
            "HSI03031562_1": {
                "indicator_code": "HSI03031562_1",
                "indicator_name": "血培养检验标本污染率",
                "canvas": {"name": "血培养检验标本污染率"},
                "profession_key": "临床检验专业医疗质量控制指标11_202604.21新",
            },
            "HSI03031560_1": {
                "indicator_code": "HSI03031560_1",
                "indicator_name": "污染的血培养检验标本数",
                "canvas": {"name": "污染的血培养检验标本数"},
                "profession_key": "临床检验专业医疗质量控制指标11_202604.21新",
            },
            "HSI03010612_2": {
                "indicator_code": "HSI03010612_2",
                "indicator_name": "实验室已开展且同时国家临床检验中心已组织的室间质评检验项目总数（补录）",
                "canvas": {"name": "实验室已开展且同时国家临床检验中心已组织的室间质评检验项目总数（补录）"},
                "profession_key": "临床检验专业医疗质量控制指标11_202604.21新",
            },
            "HSI03031578_1": {
                "indicator_code": "HSI03031578_1",
                "indicator_name": "检验危急值项目数",
                "canvas": {"name": "检验危急值项目数"},
                "profession_key": "临床检验专业医疗质量控制指标11_202604.21新",
            },
        }
        name_index = mod.build_bi_evidence_name_index(evidence)

        type_error = mod.resolve_bi_evidence_for_row(
            {"专业": "临床检验", "指标编码": "LAB_SPT_COL_SPEC_DCNT_TYPE_ERR", "指标名称": "类型不符合要求的标本数", "发文指标名称": "类型不符合要求的标本数"},
            evidence,
            name_index,
        )
        blood_culture = mod.resolve_bi_evidence_for_row(
            {"专业": "临床检验", "指标编码": "RATE_LAB_SPT_COL_BSET_DCNT_CONTAM", "指标名称": "血培养污染率", "发文指标名称": "血培养污染率"},
            evidence,
            name_index,
        )
        contaminated = mod.resolve_bi_evidence_for_row(
            {"专业": "临床检验", "指标编码": "LAB_SPT_COL_BSET_DCNT_CONTAM", "指标名称": "污染的血培养套数", "发文指标名称": "污染的血培养套数"},
            evidence,
            name_index,
        )
        eqa_available = mod.resolve_bi_evidence_for_row(
            {"专业": "临床检验", "指标编码": "LAB_SPT_ORD_ITM_DCNT_OFR_AVAIL", "指标名称": "已开展且已组织室间质评的检验项目数", "发文指标名称": "已开展且已组织室间质评的检验项目数"},
            evidence,
            name_index,
        )
        critical = mod.resolve_bi_evidence_for_row(
            {"专业": "临床检验", "指标编码": "LAB_SPT_CRV_SPEC_CNT", "指标名称": "检验危急值上报数", "发文指标名称": "同期需要通报的危急值总数"},
            evidence,
            name_index,
        )

        self.assertEqual(type_error["indicator_code"], "HSI03031553_1")
        self.assertEqual(blood_culture["indicator_code"], "HSI03031562_1")
        self.assertEqual(contaminated["indicator_code"], "HSI03031560_1")
        self.assertEqual(eqa_available["indicator_code"], "HSI03010612_2")
        self.assertEqual(critical["indicator_code"], "HSI03031578_1")

    def test_bi_evidence_enriches_source_hdw_and_binary_status_columns(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            out = root / "output"
            out.mkdir()
            profession_dir = "感染性疾病专业医疗质量控制指标16_2025版_skills"

            with (out / f"{profession_dir}__原子指标四层依赖表清单.csv").open("w", newline="", encoding="utf-8") as f:
                writer = csv.DictWriter(f, fieldnames=["指标id", "指标名称", "ADS表", "DWS表", "HDW表", "ODS表", "ODS缺失原因"])
                writer.writeheader()
                writer.writerow(
                    {
                        "指标id": "HSI0001_1",
                        "指标名称": "流感出院人次",
                        "ADS表": "ADS_INP_INF_D",
                        "DWS表": "DWS_INP_INF_D",
                        "HDW表": "INF_QCTAG_INP_ENC",
                        "ODS表": "ods_win60.inpatient_encounter\nods_win60.inp_patient_enc_diagnosis",
                        "ODS缺失原因": "",
                    }
                )

            with (out / f"{profession_dir}__每层依赖表汇总.csv").open("w", newline="", encoding="utf-8") as f:
                writer = csv.DictWriter(f, fieldnames=["层级", "表名", "字段名", "字段用途"])
                writer.writeheader()
                writer.writerow({"层级": "HDW", "表名": "INF_QCTAG_INP_ENC", "字段名": "FLU_FLAG", "字段用途": "WHERE过滤字段"})
                writer.writerow({"层级": "HDW", "表名": "INF_QCTAG_INP_ENC", "字段名": "DISCHARGE_AT", "字段用途": "SELECT字段"})
                writer.writerow({"层级": "ODS", "表名": "ods_win60.inpatient_encounter", "字段名": "discharged_at", "字段用途": "SELECT字段"})
                writer.writerow({"层级": "ODS", "表名": "ods_win60.inp_patient_enc_diagnosis", "字段名": "diagnosis_no", "字段用途": "WHERE过滤字段"})

            canvas_dir = root / "canvas-indicator-statistics" / "output" / profession_dir
            canvas_dir.mkdir(parents=True)
            (canvas_dir / "画布指标清单-原子指标.json").write_text(
                json.dumps(
                    {
                        "原子指标清单": [
                            {
                                "指标id（caliber_code）": "HSI0001_1",
                                "指标名称（caliber_name）": "流感出院人次",
                                "是否补录类": "否",
                                "指标计算sql（sql_middle）": "select sum(flu_pat_cnt) from ads_inp_inf_d",
                            }
                        ]
                    },
                    ensure_ascii=False,
                ),
                encoding="utf-8",
            )

            evidence = mod.build_bi_evidence_index(root)
            row = mod.catalog_row_to_output(
                {
                    "profession": "感染性疾病专业",
                    "indicator_code": "HSI0001_1",
                    "indicator_name": "流感出院人次",
                    "indicator_type": "原子指标",
                },
                mod.HEADERS,
            )
            enriched = mod.apply_bi_evidence_to_output(row, evidence["HSI0001_1"], mod.HEADERS)

            self.assertEqual(enriched["指标编码"], "HSI0001_1")
            self.assertIn("卫宁医院信息系统WIN60", enriched["数据来源系统"])
            self.assertIn("ods_win60.inpatient_encounter(住院就诊表)", enriched["数据来源明细表"])
            self.assertIn("ods_win60.inp_patient_enc_diagnosis(住院诊断表)", enriched["数据来源明细表"])
            self.assertIn("ods_win60.inpatient_encounter.discharged_at", enriched["数据来源明细字段"])
            self.assertIn("ods_win60.inp_patient_enc_diagnosis.diagnosis_no", enriched["数据来源明细字段"])
            self.assertNotIn("出院时间", enriched["数据来源明细字段"])
            self.assertNotIn("：", enriched["数据来源明细字段"])
            self.assertIn("ICD-10诊断字典", enriched["依赖的数据字典"])
            self.assertEqual(enriched["缺表提示"], "不缺表：现场ODS依赖表已覆盖该指标所需来源表。")
            self.assertEqual(enriched["HDW表"], "INF_QCTAG_INP_ENC")
            self.assertEqual(enriched["HDW_FLAG字段"], "FLU_FLAG")
            self.assertIn("FLU_FLAG", enriched["HDW字段中文注释"])
            self.assertTrue(enriched["是否出数"].startswith("否："))
            self.assertEqual(enriched["是否需要改造"], "否")

    def test_hdw_flag_output_prompt_counts_only_98175_as_hit(self):
        row = mod.catalog_row_to_output(
            {
                "profession": "感染性疾病专业",
                "indicator_code": "HSI0001_1",
                "indicator_name": "流感出院人次",
                "indicator_type": "原子指标",
            },
            mod.HEADERS,
        )
        evidence = {
            "indicator_code": "HSI0001_1",
            "indicator_name": "流感出院人次",
            "ods_tables": ["ods_win60.inpatient_encounter"],
            "hdw_tables": ["INF_QCTAG_INP_ENC"],
            "hdw_fields": ["INF_QCTAG_INP_ENC.FLU_FLAG|WHERE过滤字段"],
            "source_fields": ["ods_win60.inpatient_encounter.discharged_at|SELECT字段"],
        }

        enriched = mod.apply_bi_evidence_to_output(row, evidence, mod.HEADERS)

        self.assertIn("98175命中数", enriched["是否出数"])
        self.assertIn("98176未命中数", enriched["是否出数"])
        self.assertIn("只有98175计为命中", enriched["是否出数"])
        self.assertNotIn("非空有效命中", enriched["是否出数"])

    def test_bi_evidence_includes_global_indicator_code_list(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            global_dir = root / "indicator-sql-generator" / "scripts"
            global_dir.mkdir(parents=True)
            (global_dir / "indicators-list-all2.json").write_text(
                json.dumps(
                    [
                        {
                            "指标口径代码": "HSI03020015_1",
                            "指标口径名称": "营养科医床比",
                        }
                    ],
                    ensure_ascii=False,
                ),
                encoding="utf-8",
            )

            evidence = mod.build_bi_evidence_index(root)
            name_index = mod.build_bi_evidence_name_index(evidence)
            row = {
                "专业": "临床营养专业",
                "指标编码": "RATE_HR_HCM_MGT_DOC_NTR_MD",
                "指标名称": "营养科医床比",
                "发文指标名称": "营养科医床比",
            }
            resolved = mod.resolve_bi_evidence_for_row(row, evidence, name_index)

            self.assertEqual(resolved["indicator_code"], "HSI03020015_1")

    def test_bi_evidence_includes_canvas_directory_codes_without_dependency_csv(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "output").mkdir()
            canvas_dir = root / "canvas-indicator-statistics" / "output" / "临床检验专业医疗质量控制指标11_202604.21新"
            canvas_dir.mkdir(parents=True)
            (canvas_dir / "画布指标清单.json").write_text(
                json.dumps(
                    [
                        {
                            "指标id（caliber_code）": "HSI03030399_1",
                            "指标名称（caliber_name）": "室间质评项目合格率",
                        }
                    ],
                    ensure_ascii=False,
                ),
                encoding="utf-8",
            )

            evidence = mod.build_bi_evidence_index(root)

            self.assertEqual(evidence["HSI03030399_1"]["profession_key"], "临床检验专业医疗质量控制指标11_202604.21新")

    def test_resolves_by_configured_profession_canvas_before_global_name_match(self):
        evidence = {
            "HSI_TARGET": {
                "indicator_code": "HSI_TARGET",
                "indicator_name": "开放床位数",
                "canvas": {"name": "开放床位数"},
                "profession_key": "部分科室资源配置3_2025版_skills",
            },
            "HSI_GLOBAL": {
                "indicator_code": "HSI_GLOBAL",
                "indicator_name": "开放床位数",
                "canvas": {"name": "开放床位数"},
                "profession_key": "",
            },
        }
        name_index = mod.build_bi_evidence_name_index(evidence)
        row = {
            "专业": "资源配置与运行",
            "指标编码": "IP_WDI_ADM_BED_S_DCNT",
            "指标名称": "开放床位数",
            "发文指标名称": "开放床位数",
        }

        resolved = mod.resolve_bi_evidence_for_row(row, evidence, name_index)

        self.assertEqual(resolved["indicator_code"], "HSI_TARGET")


if __name__ == "__main__":
    unittest.main()
