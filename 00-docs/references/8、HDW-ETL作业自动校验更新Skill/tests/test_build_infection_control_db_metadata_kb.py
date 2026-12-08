import json
import pathlib
import sys
import tempfile
import unittest
import zipfile


ROOT = pathlib.Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

import build_infection_control_db_metadata_kb


DOCX_PREFIX = """<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:body>
"""
DOCX_SUFFIX = "</w:body></w:document>"


def paragraph(text: str) -> str:
    return f"<w:p><w:r><w:t>{text}</w:t></w:r></w:p>"


def table(rows: list[list[str]]) -> str:
    row_xml = []
    for row in rows:
        cells = "".join(f"<w:tc><w:p><w:r><w:t>{cell}</w:t></w:r></w:p></w:tc>" for cell in row)
        row_xml.append(f"<w:tr>{cells}</w:tr>")
    return f"<w:tbl>{''.join(row_xml)}</w:tbl>"


class InfectionControlDbMetadataKbTests(unittest.TestCase):
    def make_docx(self, path: pathlib.Path) -> None:
        document_xml = (
            DOCX_PREFIX
            + paragraph("1.1. 住院患者基本信息表：INPAT_BASE_INFO21")
            + table(
                [
                    ["字段名称", "中文名称", "数据类型", "可空", "主键", "备注"],
                    ["ID", "自增唯一序号", "numeric(12)", "否", "是", ""],
                    ["PATIENT_ID", "患者ID", "u5_mc64", "是", "", "患者主索引"],
                ]
            )
            + DOCX_SUFFIX
        )
        with zipfile.ZipFile(path, "w") as package:
            package.writestr("word/document.xml", document_xml)

    def test_builds_tables_fields_and_indexes_from_docx(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = pathlib.Path(tmp)
            source = root / "infection.docx"
            out_dir = root / "kb"
            self.make_docx(source)

            metadata = build_infection_control_db_metadata_kb.build(source, out_dir)

            self.assertEqual(metadata["table_count"], 1)
            self.assertEqual(metadata["field_count"], 2)
            self.assertEqual(metadata["source_schema"], "wn_infection_control")

            fields = (out_dir / "infection_control_db_metadata.fields.jsonl").read_text(encoding="utf-8").splitlines()
            self.assertEqual(len(fields), 2)
            first = json.loads(fields[0])
            self.assertEqual(first["qualified_table_name"], "wn_infection_control.INPAT_BASE_INFO")
            self.assertEqual(first["table_comment"], "住院患者基本信息表")
            self.assertTrue(first["is_primary_key"])
            self.assertFalse(first["is_nullable"])

            column_index = json.loads((out_dir / "infection_control_db_metadata.column_index.json").read_text(encoding="utf-8"))
            self.assertIn("patient_id", column_index)


if __name__ == "__main__":
    unittest.main()
