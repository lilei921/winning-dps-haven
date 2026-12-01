import importlib.util
import json
from types import SimpleNamespace
import unittest
from pathlib import Path


MODULE_PATH = Path(__file__).resolve().parents[1] / "file_to_md.py"
CONFIG_PATH = Path(__file__).resolve().parents[1] / "pdf_config_default.json"


def load_converter():
    spec = importlib.util.spec_from_file_location("file_to_md", MODULE_PATH)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module.FileToMdConverter()


class PdfTitleDetectionTest(unittest.TestCase):
    def test_default_prefixes_include_md_catalog_codes(self):
        converter = load_converter()
        self.assertIn("MD_", converter.pdf_config.get("table_prefixes"))

    def test_json_config_keeps_all_builtin_prefixes(self):
        converter = load_converter()
        config = json.loads(CONFIG_PATH.read_text(encoding="utf-8"))
        self.assertEqual(
            set(converter.pdf_config.get("table_prefixes")),
            set(config["table_prefixes"]),
        )
        for key in ("toc_detection_threshold", "single_column_threshold"):
            self.assertIn(key, config)

    def test_single_weak_keyword_does_not_make_data_row_a_header(self):
        converter = load_converter()
        keywords = converter.pdf_config.get("field_header_keywords")

        self.assertFalse(
            converter._is_field_table(
                "yljgdm 就诊医疗机构代码 varchar(32) 必填",
                keywords,
            )
        )

    def test_docx_extracts_colon_separated_table_titles_and_skips_toc(self):
        converter = load_converter()
        paragraphs = [
            SimpleNamespace(text="1.1. 导管记录表：EMNIS_CONFIG\t3"),
            SimpleNamespace(text="导管记录表：EMNIS_CONFIG"),
            SimpleNamespace(text="液体平衡表：Nursing_LiquidBalance"),
        ]

        titles = converter._extract_table_names_from_docx_paragraphs(
            paragraphs,
            converter.pdf_config.get("table_prefixes"),
        )

        self.assertEqual(
            titles,
            [
                "EMNIS_CONFIG（导管记录表）",
                "Nursing_LiquidBalance（液体平衡表）",
            ],
        )

    def test_docx_detects_headerless_field_data_rows(self):
        converter = load_converter()

        self.assertTrue(
            converter._looks_like_field_data_row(
                ["Id", "主键", "uniqueidentifier", "否", "是", ""]
            )
        )
        self.assertFalse(
            converter._looks_like_field_data_row(
                ["版本号", "修订类别", "简要备注", "日期", "变更人"]
            )
        )

    def test_docx_preserves_front_matter_and_toc_paragraphs(self):
        converter = load_converter()
        paragraphs = [
            SimpleNamespace(text="文档修订历史"),
            SimpleNamespace(text="修订类别：C = 创建，A = 增加，M = 修改，D = 删除"),
            SimpleNamespace(text="目录"),
            SimpleNamespace(text="1. 逻辑结构设计\t3"),
            SimpleNamespace(text="1.1. 导管记录表：EMNIS_CONFIG\t3"),
            SimpleNamespace(text="逻辑结构设计"),
            SimpleNamespace(text="导管记录表：EMNIS_CONFIG"),
        ]

        lines = converter._extract_docx_front_matter_lines(paragraphs)

        stripped_lines = [line.strip() for line in lines]

        self.assertIn("## 文档修订历史", stripped_lines)
        self.assertIn("## 目录", stripped_lines)
        self.assertIn("- 1.1. 导管记录表：EMNIS_CONFIG ...... 3", lines)
        self.assertNotIn("导管记录表：EMNIS_CONFIG", lines)

    def test_rejects_data_type_as_title(self):
        converter = load_converter()
        page_text = "\n".join(
            [
                "WinningCDR",
                "gjmc_bz 标准国籍名称 varchar(32) 应填",
                "hkdz 户口地址 varchar(128) 应填",
            ]
        )

        title = converter._extract_pdf_table_title(
            page_text,
            table_name_map={},
            table_prefixes=["CDR_", "DOM_", "TB_", "BIS_"],
            current_table_title="DOM_00（公共字段）",
        )

        self.assertIsNone(title)

    def test_catalog_mapping_adds_single_physical_table_to_title(self):
        converter = load_converter()
        table_name_map = {}
        table_physical_map = {}
        converter._extract_catalog_table_mappings_from_pdf_text(
            "MD_01YP 药品目录 CDR_DICT_YPML",
            table_prefixes=["CDR_", "DOM_", "MD_"],
            table_name_map=table_name_map,
            table_physical_map=table_physical_map,
        )

        title = converter._format_pdf_table_title(
            "MD_01YP",
            "药品目录",
            table_name_map,
            table_physical_map,
        )

        self.assertEqual(title, "MD_01YP（药品目录 / CDR_DICT_YPML）")

    def test_catalog_mapping_does_not_add_ambiguous_physical_table_to_title(self):
        converter = load_converter()
        table_name_map = {}
        table_physical_map = {}
        converter._extract_catalog_table_mappings_from_pdf_text(
            "\n".join(
                [
                    "DOM_00 公共字段 CDR_DICT_GGZD",
                    "DOM_00 公共字段 CDR_BRXXK_JZ",
                ]
            ),
            table_prefixes=["CDR_", "DOM_", "MD_"],
            table_name_map=table_name_map,
            table_physical_map=table_physical_map,
        )

        title = converter._format_pdf_table_title(
            "DOM_00",
            "公共字段",
            table_name_map,
            table_physical_map,
        )

        self.assertEqual(title, "DOM_00（公共字段）")

    def test_later_page_title_does_not_apply_to_leading_continuation_rows(self):
        converter = load_converter()
        page_text = "\n".join(
            [
                "WinningCDR",
                "jlzt 记录状态 varchar(10) 应填",
                "sys_id 数据的来源系统 varchar(50) 应填",
                "II.108 表 (MD_01YP)药品目录",
                "II.108.1 表 <(MD_01YP)药品目录> 的列清单",
                "代码 名称 数据类型 填写要求 注释",
            ]
        )
        leading_table = [
            ["jlzt", "记录状态", "varchar(10)", "应填", ""],
            ["sys_id", "数据的来源系统", "varchar(50)", "应填", ""],
        ]

        self.assertTrue(
            converter._page_has_later_table_title_after_table_start(
                page_text,
                leading_table,
                table_prefixes=["MD_", "DOM_", "CDR_"],
            )
        )

    def test_same_page_multiple_tables_use_nearest_preceding_title(self):
        converter = load_converter()
        page_text = "\n".join(
            [
                "II.1 表 (DOM_00)公共字段",
                "II.1.1 表 <(DOM_00)公共字段> 的列清单",
                "代码 名称 数据类型 填写要求 注释",
                "id ID bigint 必填",
                "gfzd 规范字段 varchar(max) 应填",
                "II.2 表 (DOM_01HZ)病人就诊基本信息",
                "II.2.1 表 <(DOM_01HZ)病人就诊基本信息> 的列清单",
                "代码 名称 数据类型 填写要求 注释",
                "id 唯一主键 bigint 必填",
            ]
        )

        second_table_start = page_text.rfind("代码 名称 数据类型")
        title = converter._extract_pdf_table_title(
            page_text,
            table_name_map={},
            table_prefixes=["DOM_", "CDR_"],
            current_table_title="DOM_00（公共字段）",
            before_pos=second_table_start,
        )

        self.assertEqual(title, "DOM_01HZ（病人就诊基本信息）")

    def test_chapter_name_then_camelcase_code_title(self):
        converter = load_converter()
        page_text = "\n".join(
            [
                "1.3 申请信息列表 ApplyInfoList",
                "字段名称 中文名称 数据类型 可空 主键 备注",
                "ApplyNo 申请号 int 是",
            ]
        )
        table_start = page_text.find("字段名称 中文名称 数据类型")

        title = converter._extract_pdf_table_title(
            page_text,
            table_name_map={},
            table_prefixes=["RIS_", "ACR_"],
            current_table_title=None,
            before_pos=table_start,
        )

        self.assertEqual(title, "ApplyInfoList（申请信息列表）")

    def test_later_camelcase_title_keeps_leading_rows_as_continuation(self):
        converter = load_converter()
        page_text = "\n".join(
            [
                "CardNo 卡号 varchar（30） 是",
                "HospNo 住院号 varchar（16） 是",
                "1.4 申请信息结果 ApplyInfoResult",
                "字段名称 中文名称 数据类型 可空 主键 备注",
            ]
        )
        leading_table = [
            ["CardNo", "卡号", "varchar（30）", "是", "", ""],
            ["HospNo", "住院号", "varchar（16）", "是", "", ""],
        ]

        self.assertTrue(
            converter._page_has_later_table_title_after_table_start(
                page_text,
                leading_table,
                table_prefixes=["RIS_", "ACR_"],
            )
        )

    def test_explicit_title_before_table_beats_same_header_continuation(self):
        converter = load_converter()
        page_text = "\n".join(
            [
                "1.5 汉字字库及编码 ChineseCode",
                "字段名称 中文名称 数据类型 可空 主键 备注",
                "SerialNo 序号 numeric 是",
            ]
        )
        table_start = page_text.find("字段名称 中文名称 数据类型")

        title = converter._extract_pdf_table_title(
            page_text,
            table_name_map={},
            table_prefixes=["RIS_", "ACR_"],
            current_table_title="ApplyInfoResult（申请信息结果）",
            before_pos=table_start,
        )

        self.assertEqual(title, "ChineseCode（汉字字库及编码）")

    def test_table_start_prefers_header_phrase_over_single_cell(self):
        converter = load_converter()
        page_text = "\n".join(
            [
                "代码 名称 数据类型 填写要 注释",
                "yljgdm 就诊医疗机构代码 varchar(32) 必填",
                "II.2 表 (DOM_01HZ)病人就诊基本信息",
                "II.2.1 表 <(DOM_01HZ)病人就诊基本信息> 的列清单",
                "代码 名称 数据类型 填写要 注释",
                "id 唯一主键 bigint 必填",
            ]
        )
        table = [["代码", "名称", "数据类型", "填写要求", "注释"], ["id", "唯一主键", "bigint", "必填", ""]]
        first_start = page_text.find("代码 名称 数据类型")

        second_start = converter._find_pdf_table_start_pos(page_text, table, first_start + 1)

        self.assertEqual(second_start, page_text.rfind("代码 名称 数据类型"))


if __name__ == "__main__":
    unittest.main()
