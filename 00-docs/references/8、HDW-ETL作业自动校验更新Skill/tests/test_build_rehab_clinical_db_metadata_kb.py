import json
import pathlib
import sys
import tempfile
import unittest

from docx import Document


ROOT = pathlib.Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

import build_rehab_clinical_db_metadata_kb


class RehabClinicalDbMetadataKbTests(unittest.TestCase):
    def make_docx(self, path: pathlib.Path) -> None:
        doc = Document()
        doc.add_paragraph("患者")
        doc.add_paragraph("表字段明细")
        doc.add_paragraph("RCEIS_SYNCHRO_PATIENT_INFO [患者信息表]")
        table = doc.add_table(rows=1, cols=8)
        for index, value in enumerate(["#", "字段", "名称", "数据类型", "主键", "非空", "默认值", "备注说明"]):
            table.rows[0].cells[index].text = value
        row = table.add_row().cells
        for index, value in enumerate(["1", "patient_id", "患者ID", "bigint(19)", "√", "√", "", "主索引"]):
            row[index].text = value
        row = table.add_row().cells
        for index, value in enumerate(["2", "patient_name", "患者姓名", "varchar(64)", "", "", "", ""]):
            row[index].text = value
        doc.save(path)

    def test_builds_fields_tables_and_column_indexes(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = pathlib.Path(tmp)
            source = root / "rehab.docx"
            out_dir = root / "kb"
            self.make_docx(source)

            metadata = build_rehab_clinical_db_metadata_kb.build(source, out_dir)

            self.assertEqual(metadata["table_count"], 1)
            self.assertEqual(metadata["field_count"], 2)
            self.assertEqual(metadata["source_schema"], "wn_rehab")

            fields = (out_dir / "rehab_clinical_db_metadata.fields.jsonl").read_text(encoding="utf-8").splitlines()
            self.assertEqual(len(fields), 2)
            first = json.loads(fields[0])
            self.assertEqual(first["business_domain"], "患者")
            self.assertEqual(first["qualified_table_name"], "wn_rehab.RCEIS_SYNCHRO_PATIENT_INFO")
            self.assertTrue(first["is_primary_key"])
            self.assertFalse(first["is_nullable"])

            table_index = json.loads((out_dir / "rehab_clinical_db_metadata.table_index.json").read_text(encoding="utf-8"))
            self.assertIn("wn_rehab.rceis_synchro_patient_info", table_index)

            column_index = json.loads((out_dir / "rehab_clinical_db_metadata.column_index.json").read_text(encoding="utf-8"))
            self.assertIn("patient_id", column_index)


if __name__ == "__main__":
    unittest.main()
