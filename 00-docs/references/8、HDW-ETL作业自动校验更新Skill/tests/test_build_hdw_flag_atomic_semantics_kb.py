import csv
import json
import pathlib
import sys
import tempfile
import unittest


ROOT = pathlib.Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

import build_hdw_flag_atomic_semantics_kb


class HdwFlagAtomicSemanticsKbTests(unittest.TestCase):
    def make_csv(self, path: pathlib.Path) -> None:
        headers = [
            "业务域中文名",
            "表名",
            "表中文名",
            "字段名",
            "字段描述",
            "主键",
            "类型（长度）",
            "必填",
            "原子语义",
            "脚本判定逻辑",
        ]
        rows = [
            [
                "呼吸内科",
                "RESP_QCTAG_INP_ENC",
                "呼吸内科_住院就诊记录表",
                "PTE_FLAG",
                "急性PTE标志\n术语或枚举：98175:是,98176:否",
                "否",
                "VARCHAR(8)",
                "是",
                "业务对象:患者;判定主题:急性PTE;数据来源:诊断表;判定逻辑:值域匹配",
                "ICD-10.主诊断 ∈ {I26 急性肺血栓栓塞症}",
            ]
        ]
        with path.open("w", encoding="utf-8-sig", newline="") as handle:
            writer = csv.writer(handle)
            writer.writerow(headers)
            writer.writerows(rows)

    def test_builds_atomic_semantics_indexes(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = pathlib.Path(tmp)
            source = root / "atomic.csv"
            out_dir = root / "kb"
            self.make_csv(source)

            metadata = build_hdw_flag_atomic_semantics_kb.build(source, out_dir)

            self.assertEqual(metadata["row_count"], 1)
            self.assertEqual(metadata["table_count"], 1)
            self.assertEqual(metadata["field_count"], 1)
            self.assertEqual(metadata["flag_field_count"], 1)

            field_index = json.loads((out_dir / "hdw_flag_atomic_semantics.field_index.json").read_text(encoding="utf-8"))
            item = field_index["resp_qctag_inp_enc.pte_flag"]
            self.assertEqual(item["semantic_map"]["判定主题"], "急性PTE")
            self.assertEqual(item["semantic_map"]["数据来源"], "诊断表")
            self.assertIn("ICD-10", item["script_judgement_logic"])


if __name__ == "__main__":
    unittest.main()
