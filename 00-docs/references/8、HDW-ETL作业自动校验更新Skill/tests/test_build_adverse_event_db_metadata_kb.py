import json
import pathlib
import sys
import tempfile
import unittest
import zipfile


ROOT = pathlib.Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

import build_adverse_event_db_metadata_kb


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


class AdverseEventDbMetadataKbTests(unittest.TestCase):
    def make_docx(self, path: pathlib.Path) -> None:
        document_xml = (
            DOCX_PREFIX
            + paragraph("1.5. 事件主表：AERS_EVENT12")
            + table(
                [
                    ["字段名称", "中文名称", "数据类型", "可空", "主键", "备注"],
                    ["ID", "主键ID", "u5_xh12", "否", "是", ""],
                    ["EVENTID", "事件ID", "u5_xh12", "否", "", "事件唯一号"],
                ]
            )
            + DOCX_SUFFIX
        )
        with zipfile.ZipFile(path, "w") as package:
            package.writestr("word/document.xml", document_xml)

    def test_builds_tables_fields_and_indexes_from_docx(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = pathlib.Path(tmp)
            source = root / "adverse_event.docx"
            out_dir = root / "kb"
            self.make_docx(source)

            metadata = build_adverse_event_db_metadata_kb.build(source, out_dir)

            self.assertEqual(metadata["table_count"], 1)
            self.assertEqual(metadata["field_count"], 2)
            self.assertEqual(metadata["source_schema"], "wn_aers")

            fields = (out_dir / "adverse_event_db_metadata.fields.jsonl").read_text(encoding="utf-8").splitlines()
            self.assertEqual(len(fields), 2)
            first = json.loads(fields[0])
            self.assertEqual(first["qualified_table_name"], "wn_aers.AERS_EVENT")
            self.assertEqual(first["table_comment"], "事件主表")
            self.assertTrue(first["is_primary_key"])
            self.assertFalse(first["is_nullable"])

            column_index = json.loads((out_dir / "adverse_event_db_metadata.column_index.json").read_text(encoding="utf-8"))
            self.assertIn("eventid", column_index)


if __name__ == "__main__":
    unittest.main()
