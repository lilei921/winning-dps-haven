import json
import pathlib
import sys
import tempfile
import unittest

from openpyxl import Workbook


ROOT = pathlib.Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

import build_third_party_business_kb


HEADERS = [
    "schema",
    "表名",
    "表中文说明",
    "字段序号",
    "字段名",
    "字段类型",
    "是否主键",
    "是否可为空",
    "默认值",
    "字段中文说明",
    "是否直接关联字段",
    "直接关联目标ODS",
    "直接关联目标表",
    "直接关联目标字段",
    "直接关联类型",
    "直接关联关系说明",
    "来源脚本",
    "表定义行号",
    "字段定义行号",
    "是否AI生成字段中文名",
]


class ThirdPartyBusinessKbTests(unittest.TestCase):
    def make_workbook(self, path: pathlib.Path) -> None:
        wb = Workbook()
        ws = wb.active
        ws.title = "三方中间库表结构说明"
        ws.append(HEADERS)
        ws.append(
            [
                "public",
                "MEDTECH_RIS_REPORT_RESULT",
                "检查医技报告结果",
                1,
                "REPORT_ID",
                "varchar(64)",
                "是",
                "否",
                None,
                "报告ID",
                "是",
                "ods_win60",
                "medtech_ris_report_result",
                "report_id",
                "等值",
                "三方结果表落 ODS",
                "dbo.sql",
                10,
                11,
                None,
            ]
        )
        ws.append(
            [
                "public",
                "DICT_DEPT",
                "科室字典",
                1,
                "DEPT_ID",
                "varchar(64)",
                "是",
                "否",
                None,
                "科室ID",
                "否",
                None,
                None,
                None,
                None,
                None,
                "dbo.sql",
                20,
                21,
                None,
            ]
        )
        wb.save(path)

    def test_builds_fields_tables_relations_and_result_table_indexes(self):
        with tempfile.TemporaryDirectory() as tmp:
            tmp_path = pathlib.Path(tmp)
            source = tmp_path / "third_party.xlsx"
            out_dir = tmp_path / "kb"
            self.make_workbook(source)

            metadata = build_third_party_business_kb.build(source, out_dir)

            self.assertEqual(metadata["field_count"], 2)
            self.assertEqual(metadata["table_count"], 2)
            self.assertEqual(metadata["direct_relation_count"], 1)
            self.assertEqual(metadata["result_table_count"], 1)

            fields = (out_dir / "third_party_business_metadata.fields.jsonl").read_text(encoding="utf-8").splitlines()
            self.assertEqual(len(fields), 2)
            field = json.loads(fields[0])
            self.assertEqual(field["qualified_table_name"], "public.MEDTECH_RIS_REPORT_RESULT")
            self.assertTrue(field["has_direct_relation"])

            table_index = json.loads((out_dir / "third_party_business_metadata.table_index.json").read_text(encoding="utf-8"))
            self.assertIn("public.medtech_ris_report_result", table_index)

            relation_index = json.loads((out_dir / "third_party_business_metadata.relation_index.json").read_text(encoding="utf-8"))
            self.assertEqual(relation_index[0]["target_table"], "medtech_ris_report_result")

            result_index = json.loads((out_dir / "third_party_business_metadata.result_table_index.json").read_text(encoding="utf-8"))
            self.assertIn("public.medtech_ris_report_result", result_index)
            self.assertNotIn("public.dict_dept", result_index)


if __name__ == "__main__":
    unittest.main()
