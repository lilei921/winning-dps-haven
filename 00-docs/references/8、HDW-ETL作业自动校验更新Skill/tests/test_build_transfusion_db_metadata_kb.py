import json
import pathlib
import sys
import tempfile
import unittest


ROOT = pathlib.Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))

import build_transfusion_db_metadata_kb


class TransfusionDbMetadataKbTests(unittest.TestCase):
    def test_builds_tables_fields_indexes_from_transfusion_sql(self):
        sql = """/*
XK_BLOODAPPLY(输血申请)
*/
IF NOT EXISTS (SELECT * FROM DBO.SYSOBJECTS WHERE NAME = 'XK_BLOODAPPLY' AND XTYPE = 'U')
CREATE TABLE XK_BLOODAPPLY
(
    APPLYID        INT IDENTITY(1, 1)     NOT NULL,          -- 主键ID
    PATIENTID      VARCHAR(50)            NULL,              -- 患者ID
    APPLYTIME      DATETIME               NULL DEFAULT GETDATE(), -- 申请时间
    CONSTRAINT PK_XK_BLOODAPPLY PRIMARY KEY (APPLYID)
)
GO
"""
        with tempfile.TemporaryDirectory() as tmp:
            root = pathlib.Path(tmp)
            source = root / "08 表结构设计-输血.sql"
            out_dir = root / "kb"
            source.write_text(sql, encoding="utf-8")

            metadata = build_transfusion_db_metadata_kb.build(source, out_dir)

            self.assertEqual(metadata["table_count"], 1)
            self.assertEqual(metadata["field_count"], 3)
            self.assertEqual(metadata["source_schema"], "transfusion")

            fields = (out_dir / "transfusion_db_metadata.fields.jsonl").read_text(encoding="utf-8").splitlines()
            self.assertEqual(len(fields), 3)
            first = json.loads(fields[0])
            self.assertEqual(first["qualified_table_name"], "transfusion.XK_BLOODAPPLY")
            self.assertEqual(first["original_qualified_table_name"], "dbo.XK_BLOODAPPLY")
            self.assertEqual(first["table_comment"], "输血申请")
            self.assertEqual(first["column_comment"], "主键ID")
            self.assertTrue(first["is_primary_key"])
            self.assertFalse(first["is_nullable"])

            third = json.loads(fields[2])
            self.assertEqual(third["column_name"], "APPLYTIME")
            self.assertEqual(third["default_value"], "GETDATE()")

            table_index = json.loads((out_dir / "transfusion_db_metadata.table_index.json").read_text(encoding="utf-8"))
            self.assertIn("transfusion.xk_bloodapply", table_index)
            self.assertEqual(table_index["transfusion.xk_bloodapply"]["primary_key_columns"], ["APPLYID"])

            column_index = json.loads((out_dir / "transfusion_db_metadata.column_index.json").read_text(encoding="utf-8"))
            self.assertIn("patientid", column_index)


if __name__ == "__main__":
    unittest.main()
