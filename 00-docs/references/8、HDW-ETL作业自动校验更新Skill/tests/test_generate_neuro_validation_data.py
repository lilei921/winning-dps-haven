import unittest

from scripts import generate_neuro_validation_data as mod


class GenerateNeuroValidationDataTests(unittest.TestCase):
    def test_composite_business_standard_labels_numerator_and_denominator_only_for_composite(self):
        records = [
            {
                "indicator_name": "甲指标",
                "definition_original": "甲定义",
                "biz_calculation": "甲计算",
                "biz_filter_condition": "甲筛选",
            },
            {
                "indicator_name": "乙指标",
                "definition_original": "乙定义",
                "biz_calculation": "乙计算",
                "biz_filter_condition": "乙筛选",
            },
        ]
        atoms = {
            "HSI0001_1": {"指标名称（caliber_name）": "甲指标"},
            "HSI0001_2": {"指标名称（caliber_name）": "乙指标"},
        }

        composite = mod.composite_business_standard(
            ["HSI0001_1", "HSI0001_2"],
            atoms,
            records,
            None,
            "复合指标",
        )
        atomic = mod.business_standard(records[0], "甲指标")

        self.assertIn("1、分子：甲定义", composite)
        self.assertIn("4、分母：乙定义", composite)
        self.assertLess(composite.index("分子："), composite.index("分母："))
        self.assertNotIn("分子", atomic)
        self.assertNotIn("分母", atomic)

    def test_reform_method_names_specific_node_form_or_function(self):
        self.assertEqual(
            mod.reform_type_and_method(True, "ods_emr.record_note", "发作频率记录完整率"),
            ("病历模版", "增加病历节点：发作频率记录完整率结构化记录节点"),
        )
        self.assertEqual(
            mod.reform_type_and_method(True, "ods_assessment.scale_result", "卒中吞咽功能评估完成率"),
            ("评估表单", "增加评估表单：卒中吞咽功能评估完成率评估表单"),
        )
        self.assertEqual(
            mod.reform_type_and_method(True, "ods_win60.inpatient_encounter", "癫痫患者出院人次"),
            ("系统功能", "增加系统功能：癫痫患者出院人次数据采集与质控标识维护功能"),
        )


if __name__ == "__main__":
    unittest.main()
