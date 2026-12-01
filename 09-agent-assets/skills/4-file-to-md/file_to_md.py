#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""
文件转Markdown格式工具 - 通用版本
支持: Word(.docx), Excel(.xlsx/.xls), PDF(.pdf), TXT(.txt), SQL(.sql)

核心功能：
- 智能换行处理：单元格内换行符自动删除（避免"DATETI ME"等错误）
- 多格式表名识别：支持多种PDF文档格式的表名提取
- 续表检测：智能识别跨页续表和同页多表
- 目录页跳过：自动识别并跳过目录页的单列表格

PDF转换支持：
- 目录页识别与跳过（单列表格、带页码链接的目录）
- 多种表名格式识别（章节编号+表代码、表代码(中文表名)、中文表名（表代码）等）
- 跨页续表智能检测
- 字段表自动识别（根据表头关键字）

Word转换支持：
- 多格式表名提取（段落、章节编号、表代码前缀）
- 续表检测
"""

import argparse
import os
import sys
import re
import json
from pathlib import Path

# 设置UTF-8编码
if sys.stdout.encoding != 'utf-8':
    sys.stdout.reconfigure(encoding='utf-8')


class PDFConfig:
    """PDF转换配置类 - 支持自定义文档结构识别模式"""

    def __init__(self, config_dict=None):
        """初始化配置

        Args:
            config_dict: 配置字典，None则使用默认配置
        """
        # 默认配置（兼容多种文档格式）
        self.default_config = {
            # 表名前缀模式（用于识别表代码）
            # 医疗系统：TB_, BIS_, LIS_, HIS_, SYS_, TB_DIC_, TB_EMR_, TB_HIS_, TB_YL_
            # 数据中心：CDR_, DOM_, TM_, TAB_
            # 通用：T_, DIM_, DWS_, ADS_, ODR_
            'table_prefixes': [
                'TB_', 'TM_', 'BIS_', 'LIS_', 'HIS_', 'SYS_',
                'CDR_', 'DOM_', 'MD_', 'TAB_', 'T_', 'DIM_', 'DWS_', 'ADS_', 'ODR',
                'TB_DIC_', 'TB_EMR_', 'TB_HIS_', 'TB_YL_', 'TB_CIS_', 'TB_MZ_', 'TB_YG_',
                'BIS5_', 'BIS_BLOOD_', 'LIS_INSPECTION_', 'SYS_USER_', 'SYS_ROLE_',
                'MAHP_', 'JHCDR_', 'JHSYS_', 'JHINPAT_', 'JHAUTH_', 'JHWD_', 'JHMR_',
                'JHPAT_', 'JHKBS_', 'JH_', 'PAT_'
            ],

            # 字段表头关键字（用于识别字段结构表）
            # 优先级高的关键字放在前面
            'field_header_keywords': ['序号', '字段名', '字段', '代码', '名称', '类型', '数据类型', '说明', '备注'],

            # 续表标记
            'continuation_mark': '（续）',

            # 前几页提取目录的范围（用于建立表名映射）
            'catalog_extract_pages': 5,

            # 目录页检测阈值（超过此数量的目录条目认为是目录页）
            'toc_detection_threshold': 5,

            # 单列表格跳过阈值（列数小于等于此值且不是字段表则跳过）
            'single_column_threshold': 2,
        }

        if config_dict:
            self.config = {**self.default_config, **config_dict}
        else:
            self.config = self.default_config

    def get(self, key, default=None):
        """获取配置项"""
        return self.config.get(key, default)

    def set(self, key, value):
        """设置配置项"""
        self.config[key] = value

    def load_from_file(self, config_path):
        """从JSON文件加载配置"""
        with open(config_path, 'r', encoding='utf-8') as f:
            config_dict = json.load(f)
            self.config = {**self.default_config, **config_dict}

    def save_to_file(self, config_path):
        """保存配置到JSON文件"""
        with open(config_path, 'w', encoding='utf-8') as f:
            json.dump(self.config, f, indent=2, ensure_ascii=False)


class FileToMdConverter:
    """文件转MD格式转换器 - 通用版本"""

    def __init__(self, pdf_config=None):
        """初始化转换器

        Args:
            pdf_config: PDFConfig对象，None则使用默认配置
        """
        self.supported_formats = ['.docx', '.xlsx', '.xls', '.pdf', '.txt', '.sql']
        self.pdf_config = pdf_config or PDFConfig()

    def convert(self, input_path: str, output_path: str = None):
        """转换文件为MD格式"""
        input_path = Path(input_path)

        if not input_path.exists():
            raise FileNotFoundError(f"文件不存在: {input_path}")

        if output_path is None:
            output_path = input_path.with_suffix('.md')
        else:
            output_path = Path(output_path)

        ext = input_path.suffix.lower()

        if ext == '.docx':
            self._convert_docx(input_path, output_path)
        elif ext in ['.xlsx', '.xls']:
            self._convert_excel(input_path, output_path)
        elif ext == '.pdf':
            self._convert_pdf(input_path, output_path)
        elif ext == '.txt':
            self._convert_txt(input_path, output_path)
        elif ext == '.sql':
            self._convert_sql(input_path, output_path)
        else:
            raise ValueError(f"不支持的文件格式: {ext}")

        print(f"✅ 已生成MD文件: {output_path}")
        return str(output_path)

    def _convert_docx(self, input_path: Path, output_path: Path):
        """转换Word文档"""
        try:
            from docx import Document
        except ImportError:
            raise ImportError("请安装python-docx: pip install python-docx")

        doc = Document(str(input_path))
        md_lines = []

        title = input_path.stem
        md_lines.append(f"# {title}\n")
        md_lines.append(f"> 文档转换自: {input_path.name}\n")
        md_lines.extend(self._extract_docx_front_matter_lines(doc.paragraphs))

        table_prefixes = self.pdf_config.get('table_prefixes')
        field_header_keywords = self.pdf_config.get('field_header_keywords')

        # 预提取表名列表
        table_names = self._extract_table_names_from_docx_paragraphs(doc.paragraphs, table_prefixes)

        # 处理表格
        last_table_title = None
        last_headers = None
        field_table_count = 0
        table_name_queue = list(table_names)  # 表名队列，按顺序分配给表格

        for table in doc.tables:
            if len(table.rows) < 1:
                continue

            header_cells = [cell.text.strip().replace('\n', '') for cell in table.rows[0].cells]
            header_text = ' '.join(header_cells).lower()
            data_start_idx = 1

            # 检查是否是字段表
            is_field_table = self._is_field_table(header_text, field_header_keywords)
            if (
                not is_field_table
                and table_name_queue
                and self._looks_like_field_data_row(header_cells)
            ):
                is_field_table = True
                data_start_idx = 0
                if last_headers and len(last_headers) == len(header_cells):
                    header_cells = last_headers
                else:
                    header_cells = ['字段名', '中文名称', '数据类型', '可空', '主键', '备注'][:len(header_cells)]

            if not is_field_table:
                continue

            # 续表检测 - 改进逻辑：
            # 1. 如果表名队列有新表名，则不是续表
            # 2. 如果表头相同但没有新表名，检查字段序号是否连续
            has_new_table_name = len(table_name_queue) > 0
            if has_new_table_name:
                is_continuation = False
            else:
                # 无新表名，检查是否真的是续表（表头相同且有前表）
                is_continuation = (last_headers and header_cells == last_headers and last_table_title)

            # 提取表名
            if not is_continuation and len(table_name_queue) > 0:
                # 从队列取出表名
                table_title = table_name_queue.pop(0)
            else:
                table_title = self._extract_docx_table_title(table, table_names, field_table_count,
                                                             last_table_title, is_continuation, table_prefixes)

            if is_continuation and not table_title.endswith(self.pdf_config.get('continuation_mark')):
                table_title = last_table_title + self.pdf_config.get('continuation_mark')

            md_lines.append(f"\n## {table_title}\n")
            md_lines.append("| " + " | ".join(header_cells) + " |")
            md_lines.append("| " + " | ".join(["---"] * len(header_cells)) + " |")

            for row in table.rows[data_start_idx:]:
                cells = [cell.text.strip().replace('\n', '').replace('|', r'\|') for cell in row.cells]
                md_lines.append("| " + " | ".join(cells) + " |")

            md_lines.append(f"\n**共 {len(table.rows)-data_start_idx} 个字段**\n")

            if not is_continuation:
                last_table_title = table_title
            last_headers = header_cells
            field_table_count += 1

        self._write_file(output_path, md_lines)

    def _extract_docx_front_matter_lines(self, paragraphs):
        """Extract front matter paragraphs such as revision notes and TOC."""
        lines = []
        in_toc = False
        seen_toc_entry = False

        for para in paragraphs:
            text = str(para.text or '').strip()
            if not text:
                continue

            if text == '目录':
                lines.append("\n## 目录\n")
                in_toc = True
                continue

            if in_toc:
                if self._is_docx_toc_entry(text):
                    lines.append(f"- {self._format_docx_toc_entry(text)}")
                    seen_toc_entry = True
                    continue
                if seen_toc_entry:
                    break

            if not in_toc:
                if text.endswith('历史') or text.endswith('说明'):
                    lines.append(f"\n## {text}\n")
                else:
                    lines.append(text)

        if lines:
            lines.append("")
        return lines

    def _is_docx_toc_entry(self, text):
        """Return True for Word TOC paragraphs like `1.1. Name\t3`."""
        text = str(text or '').strip()
        return bool(
            re.match(r'^\d+(?:\.\d+)*\.?\s+.+\t\s*\d+\s*$', text)
            or re.match(r'^\d+(?:\.\d+)*\.?\s+.+\.{2,}\s*\d+\s*$', text)
        )

    def _format_docx_toc_entry(self, text):
        """Normalize a Word TOC entry for Markdown."""
        return re.sub(r'\t+', ' ...... ', str(text or '').strip())

    def _extract_table_names_from_docx_paragraphs(self, paragraphs, table_prefixes):
        """从Word段落中提取表名列表"""
        table_names = []

        for para in paragraphs:
            text = para.text.strip()
            if not text:
                continue
            if '\t' in text and re.search(r'\t\s*\d+\s*$', text):
                continue

            # 格式1：章节编号 + 中文表名 + （表代码）
            pattern1 = r'\d+\.\d+(?:\.\d+)?\s*([^\（]+)\（([A-Za-z_]+)\）'
            match1 = re.search(pattern1, text)
            if match1:
                chinese_name = match1.group(1).strip()
                table_code = match1.group(2).strip()
                if self._matches_any_prefix(table_code, table_prefixes):
                    table_names.append(f"{chinese_name}（{table_code}）")
                    continue

            # 格式2：章节编号 + 表代码(中文表名)
            pattern2 = r'\d+\.\d+\.?\s*([A-Z_]+)\s*[\(（]([^）\)]+)[\)）]'
            match2 = re.search(pattern2, text)
            if match2:
                table_code = match2.group(1).strip()
                chinese_name = match2.group(2).strip()
                if self._matches_any_prefix(table_code, table_prefixes) and len(chinese_name) > 3:
                    table_names.append(f"{table_code}（{chinese_name}）")
                    continue

            # 格式3：表代码（中文表名）- 通用格式
            # 格式3a：表代码表（中文表名）- 带"表"字（如Masthead表（标本基本信息表））
            pattern3a = r'([A-Za-z_][A-Za-z0-9_]+)表\s*[（(]([^）)]+)[）)]'
            match3a = re.search(pattern3a, text)
            if match3a:
                table_code = match3a.group(1).strip()
                chinese_name = match3a.group(2).strip()
                if len(chinese_name) >= 3:  # 修改：>=3 而不是 >3，支持"用户表"等短名称
                    table_names.append(f"{table_code}（{chinese_name}）")
                    continue

            # 格式3b：表代码（中文表名）- 不带"表"字（如BIS_PATIENT_INFO（用血患者最新信息表））
            pattern3b = r'([A-Z_][A-Z0-9_]+)\s*[（(]([^）)]+)[）)]'
            match3b = re.search(pattern3b, text)
            if match3b:
                table_code = match3b.group(1).strip()
                chinese_name = match3b.group(2).strip()
                if self._matches_any_prefix(table_code, table_prefixes) and len(chinese_name) >= 3:
                    table_names.append(f"{table_code}（{chinese_name}）")
                    continue
                # 无标准前缀但中文表名长度足够（如Masthead、Mastresult）
                if len(chinese_name) >= 5 and len(table_code) > 3:
                    table_names.append(f"{table_code}（{chinese_name}）")
                    continue

            # 格式4：中文表名：表代码，如：液体平衡表：Nursing_LiquidBalance
            pattern4 = r'^(?:\d+\.\d+\.?\s*)?([^：:\t]+?)\s*[：:]\s*([A-Za-z_][A-Za-z0-9_]+)\s*$'
            match4 = re.search(pattern4, text)
            if match4:
                chinese_name = match4.group(1).strip()
                table_code = match4.group(2).strip()
                if len(chinese_name) >= 3 and self._is_valid_table_code_candidate(table_code, table_prefixes):
                    table_names.append(f"{table_code}（{chinese_name}）")
                    continue

        return table_names

    def _looks_like_field_data_row(self, cells):
        """Return True when a table row looks like field metadata, not a header."""
        if not cells or len(cells) < 3:
            return False

        first_cell = str(cells[0] or '').strip()
        third_cell = str(cells[2] or '').strip()
        if not first_cell or not third_cell:
            return False
        if self._is_field_table(' '.join(str(c or '') for c in cells), self.pdf_config.get('field_header_keywords')):
            return False

        normalized_type = re.sub(r'[（(].*?[）)]', '', third_cell).strip().lower()
        return bool(
            re.match(r'^[A-Za-z_][A-Za-z0-9_]*$', first_cell)
            and self._is_sql_data_type_token(normalized_type)
        )

    def _extract_docx_table_title(self, table, table_names, field_table_count,
                                  last_table_title, is_continuation, table_prefixes):
        """从Word表格中提取表名"""
        if is_continuation:
            return last_table_title + self.pdf_config.get('continuation_mark')

        # 从表格内容提取
        if len(table.rows) > 1:
            first_row_text = ' '.join([c.text.strip() for c in table.rows[1].cells])
            pattern = r'([A-Z_]+)\s*[\(（]([^）\)]+)[\)）]'
            match = re.search(pattern, first_row_text)
            if match:
                table_code = match.group(1).strip()
                chinese_name = match.group(2).strip()
                if self._matches_any_prefix(table_code, table_prefixes) and len(chinese_name) > 3:
                    return f"{table_code}（{chinese_name}）"

        # 使用预提取的表名
        if field_table_count < len(table_names):
            return table_names[field_table_count]

        return f"表格_{field_table_count + 1}"

    def _convert_excel(self, input_path: Path, output_path: Path):
        """转换Excel文档"""
        try:
            import pandas as pd
        except ImportError:
            raise ImportError("请安装pandas和openpyxl: pip install pandas openpyxl")

        xl = pd.ExcelFile(str(input_path))
        md_lines = []

        title = input_path.stem
        md_lines.append(f"# {title}\n")
        md_lines.append(f"> 文档转换自: {input_path.name}\n")

        if '表说明' in xl.sheet_names and '结构说明' in xl.sheet_names:
            self._convert_hdw_excel(input_path, output_path, md_lines)
        else:
            self._convert_generic_excel(input_path, output_path, md_lines, xl)

        self._write_file(output_path, md_lines)

    def _convert_hdw_excel(self, input_path: Path, output_path: Path, md_lines: list):
        """转换HDW格式的Excel"""
        import pandas as pd

        df_tables = pd.read_excel(str(input_path), sheet_name='表说明')
        df_fields = pd.read_excel(str(input_path), sheet_name='结构说明')

        md_lines.append("\n## 表清单概览\n")
        md_lines.append("| 表编码 | 表名称 | 域 | 主题 | 表序号 |")
        md_lines.append("| --- | --- | --- | --- | --- |")

        for _, row in df_tables.iterrows():
            md_lines.append(f"| {row.get('tab_code', '')} | {row.get('tab_name', '')} | {row.get('domain_note', '')} | {row.get('subject_note', '')} | {row.get('tab_sno', '')} |")

        md_lines.append(f"\n**共 {len(df_tables)} 张表**\n")

        md_lines.append("\n## 字段结构详情\n")
        tables = df_fields.groupby('tab_code')

        for tab_code in df_tables['tab_code'].values:
            table_info = df_tables[df_tables['tab_code'] == tab_code]
            if len(table_info) > 0:
                tab_name = table_info.iloc[0]['tab_name']
            else:
                tab_name = tab_code

            md_lines.append(f"\n### {tab_code}（{tab_name}）\n")

            if tab_code in tables.groups:
                table_fields = tables.get_group(tab_code).sort_values('col_id')

                md_lines.append("| 序号 | 字段编码 | 字段名称 | 字段说明 | 数据类型 | 长度 | 主键 |")
                md_lines.append("| --- | --- | --- | --- | --- | --- | --- |")

                for _, field in table_fields.iterrows():
                    pk_flag = "✓" if pd.notna(field.get('pk_seq')) and field['pk_seq'] > 0 else ""
                    col_note = str(field.get('col_note', '')).replace('\n', ' ').replace('|', r'\|') if pd.notna(field.get('col_note')) else ""
                    md_lines.append(f"| {field.get('col_id', '')} | {field.get('col_code', '')} | {field.get('col_name', '')} | {col_note} | {field.get('data_type', '')} | {field.get('data_length', '')} | {pk_flag} |")

    def _convert_generic_excel(self, input_path: Path, output_path: Path, md_lines: list, xl):
        """转换通用格式的Excel"""
        import pandas as pd

        for sheet_name in xl.sheet_names:
            df = pd.read_excel(str(input_path), sheet_name=sheet_name)

            md_lines.append(f"\n## {sheet_name}\n")
            md_lines.append(f"**共 {len(df)} 行数据, {len(df.columns)} 列**\n")

            headers = [str(col).replace('|', r'\|') for col in df.columns]
            md_lines.append("| " + " | ".join(headers) + " |")
            md_lines.append("| " + " | ".join(["---"] * len(headers)) + " |")

            display_rows = min(len(df), 100)
            for i in range(display_rows):
                row_values = [str(v).replace('\n', '').replace('|', r'\|') if pd.notna(v) else '' for v in df.iloc[i].values]
                md_lines.append("| " + " | ".join(row_values) + " |")

            if len(df) > 100:
                md_lines.append(f"\n*...仅显示前100行，共{len(df)}行*\n")

    def _convert_pdf(self, input_path: Path, output_path: Path):
        """转换PDF文档 - 通用版本"""
        try:
            import pdfplumber
        except ImportError:
            raise ImportError("请安装pdfplumber: pip install pdfplumber")

        md_lines = []
        title = input_path.stem
        md_lines.append(f"# {title}\n")
        md_lines.append(f"> 文档转换自: {input_path.name}\n")

        config = self.pdf_config
        table_prefixes = config.get('table_prefixes')
        continuation_mark = config.get('continuation_mark')
        catalog_extract_pages = config.get('catalog_extract_pages')
        toc_detection_threshold = config.get('toc_detection_threshold')
        single_column_threshold = config.get('single_column_threshold')
        field_header_keywords = config.get('field_header_keywords')

        # 表名映射（从目录页提取）
        table_name_map = {}
        table_physical_map = {}

        # 当前处理的表信息（用于续表检测）
        current_table_title = None
        current_table_headers = None  # 记录前一个表的表头
        current_table_last_field_no = None  # 记录前一个表最后一个字段序号

        with pdfplumber.open(str(input_path)) as pdf:
            md_lines.append(f"\n**共 {len(pdf.pages)} 页**\n")

            # 第一步：从前几页提取表名映射
            for i in range(min(catalog_extract_pages, len(pdf.pages))):
                page_text = pdf.pages[i].extract_text() or ""
                self._extract_table_names_from_pdf_text(page_text, table_prefixes, table_name_map)
                self._extract_catalog_table_mappings_from_pdf_text(
                    page_text, table_prefixes, table_name_map, table_physical_map
                )

            # 第二步：遍历所有页面处理表格
            for i, page in enumerate(pdf.pages):
                md_lines.append(f"\n## 第 {i+1} 页\n")

                page_text = page.extract_text() or ""

                # 检测是否是目录页
                is_toc_page = self._is_toc_page(page_text, toc_detection_threshold)

                tables = page.extract_tables()

                if tables and not is_toc_page:
                    page_table_search_pos = 0
                    for j, table in enumerate(tables):
                        if not table or len(table) < 1:
                            continue

                        table_start_pos = self._find_pdf_table_start_pos(page_text, table, page_table_search_pos)
                        if table_start_pos >= 0:
                            page_table_search_pos = table_start_pos + 1

                        num_cols = len(table[0]) if table[0] else 0
                        first_row = [str(cell).replace('\n', '').strip() if cell else '' for cell in table[0]]
                        first_row_text = ' '.join(first_row).lower()

                        # 检查是否是字段表
                        is_field_table = self._is_field_table(first_row_text, field_header_keywords)

                        # 跳过单列表格（通常是目录页残留）
                        if num_cols <= single_column_threshold and not is_field_table:
                            continue

                        explicit_table_title = self._extract_pdf_table_title(
                            page_text, table_name_map, table_prefixes, current_table_title,
                            table_physical_map, before_pos=table_start_pos
                        )

                        # 增强的续表检测逻辑
                        is_continuation = self._detect_pdf_continuation_enhanced(
                            j, first_row, first_row_text,
                            current_table_title, current_table_headers,
                            current_table_last_field_no,
                            field_header_keywords, table
                        )

                        if explicit_table_title:
                            is_continuation = False

                        if (
                            not is_continuation
                            and j == 0
                            and current_table_title
                            and not is_field_table
                            and self._page_has_later_table_title_after_table_start(page_text, table, table_prefixes)
                        ):
                            is_continuation = True

                        if is_continuation and current_table_title:
                            # 续表：使用前一个表名 + 续表标记
                            table_title = current_table_title + continuation_mark
                        else:
                            # 提取新表名
                            table_title = explicit_table_title
                            if table_title:
                                current_table_title = table_title.replace(continuation_mark, '')
                            else:
                                # 备用：从表格内容或映射中查找
                                table_title = self._fallback_table_title_enhanced(
                                    table, table_name_map, table_prefixes, current_table_title, i)
                                if table_title:
                                    current_table_title = table_title.replace(continuation_mark, '')
                                else:
                                    # 关键修复：当续表检测返回False时，不应该强制使用前一个表名
                                    # 检查字段序号是否从1开始，如果是，这肯定是新表
                                    is_new_table_by_field_no = False
                                    if table and len(table) > 1 and table[1] and table[1][0]:
                                        try:
                                            first_field_no = int(str(table[1][0]).strip())
                                            if first_field_no == 1:
                                                is_new_table_by_field_no = True
                                        except:
                                            pass

                                    if is_new_table_by_field_no:
                                        # 字段序号从1开始，肯定是新表，生成新表名
                                        table_title = f"表格_{i+1}_{j+1}_新表"
                                        current_table_title = table_title
                                    elif current_table_title:
                                        # 只有当字段序号不从1开始时，才使用前一个表名作为续表
                                        table_title = current_table_title + continuation_mark
                                        is_continuation = True
                                    else:
                                        table_title = f"表格_{i+1}_{j+1}"

                        md_lines.append(f"\n### {table_title}\n")
                        headers = [str(cell).replace('\n', '').replace('|', r'\|') if cell else '' for cell in table[0]]
                        md_lines.append("| " + " | ".join(headers) + " |")
                        md_lines.append("| " + " | ".join(["---"] * len(headers)) + " |")

                        for row in table[1:]:
                            row_values = [str(cell).replace('\n', '').replace('|', r'\|') if cell else '' for cell in row]
                            md_lines.append("| " + " | ".join(row_values) + " |")

                        # 更新当前表状态（用于下一个表格的续表检测）
                        if not is_continuation:
                            current_table_headers = headers
                            # 获取最后一个字段序号（从最后一行数据）
                            if len(table) > 1 and table[-1] and table[-1][0]:
                                try:
                                    current_table_last_field_no = int(str(table[-1][0]).strip())
                                except:
                                    current_table_last_field_no = None
                        else:
                            # 续表时更新字段序号（获取最后一行）
                            if len(table) > 1 and table[-1] and table[-1][0]:
                                try:
                                    current_table_last_field_no = int(str(table[-1][0]).strip())
                                except:
                                    pass

                elif is_toc_page:
                    # 目录页：提取表名映射，但不输出表格
                    self._extract_table_names_from_pdf_text(page_text, table_prefixes, table_name_map)
                    self._extract_catalog_table_mappings_from_pdf_text(
                        page_text, table_prefixes, table_name_map, table_physical_map
                    )

                elif page_text and not tables:
                    md_lines.append(f"\n```\n{page_text}\n```\n")

        self._write_file(output_path, md_lines)

    def _is_toc_page(self, page_text, threshold):
        """检测是否是目录页"""
        # 目录页特征1：大量带页码链接的条目
        toc_pattern1 = r'\d+\.\d+(?:\.\d+)?\s*[^\（]*\（[A-Za-z_]+\）\s*[\.\.\.\.\－\-]+\s*\d+'
        matches1 = re.findall(toc_pattern1, page_text)
        if len(matches1) > threshold:
            return True

        # 目录页特征2：大量章节编号条目
        toc_pattern2 = r'\d+\.\d+\.?\s+[A-Z_]+\s*[\(（]'
        matches2 = re.findall(toc_pattern2, page_text)
        if len(matches2) > threshold * 2:
            return True

        return False

    def _is_field_table(self, header_text, keywords):
        """检测是否是字段表"""
        header_lower = header_text.lower()
        strong_keywords = {'序号', '字段名', '字段编码', '字段名称', '数据类型'}
        weak_keywords = {'字段', '代码', '名称', '类型', '说明', '备注'}

        matched_strong = {
            kw for kw in strong_keywords
            if kw.lower() in header_lower
        }
        matched_weak = {
            kw for kw in weak_keywords
            if kw.lower() in header_lower
        }

        if matched_strong:
            return True
        return len(matched_weak) >= 2

    def _detect_pdf_continuation(self, table_idx, first_row, first_row_text,
                                 current_table_title, field_header_keywords):
        """检测PDF跨页续表（原始方法）"""
        if table_idx != 0 or not current_table_title:
            return False

        # 续表特征：第一行不包含字段表头关键字，但包含数字序号
        first_cell = first_row[0] if first_row else ''

        # 如果第一单元格是数字序号，且表头不包含字段关键字
        if first_cell.isdigit() and not self._is_field_table(first_row_text, field_header_keywords):
            return True

        return False

    def _detect_pdf_continuation_enhanced(self, table_idx, first_row, first_row_text,
                                          current_table_title, current_table_headers,
                                          current_table_last_field_no,
                                          field_header_keywords, table):
        """增强的PDF续表检测 - 多重条件判断"""

        # 调试输出（开启以诊断问题）
        DEBUG = False
        if DEBUG:
            print(f"\n[DEBUG] 续表检测开始:")
            print(f"  table_idx={table_idx}")
            print(f"  current_table_title={current_table_title}")
            print(f"  current_table_last_field_no={current_table_last_field_no}")
            print(f"  first_row[:3]={first_row[:3] if first_row else 'empty'}")

        # 条件1：必须有前一个表
        if not current_table_title:
            if DEBUG: print("  条件1: 无前表，返回False")
            return False

        # 条件2：同一页的第一个表格（跨页续表特征）
        if table_idx != 0:
            if DEBUG: print(f"  条件2: table_idx={table_idx}!=0，返回False")
            return False

        # 关键条件3：字段序号检测（优先级最高）
        # 首先检查第一行是否是数据行（无表头的续表）
        first_cell = first_row[0] if first_row else ''
        if first_cell.isdigit():
            # 第一行就是数据行（无表头），检查序号
            try:
                first_field_no = int(str(first_cell).strip())
                if DEBUG: print(f"  条件3(无表头): first_field_no={first_field_no}")

                # 序号为1：明确是新表
                if first_field_no == 1:
                    if DEBUG: print("  条件3: 字段序号=1，返回False（新表）")
                    return False

                # 序号与前表连续：明确是续表
                if current_table_last_field_no and first_field_no == current_table_last_field_no + 1:
                    if DEBUG: print(f"  条件3: 序号连续({current_table_last_field_no}->{first_field_no})，返回True")
                    return True

                # 【通用修复】序号个位数匹配检测
                # PDF解析时，两位数序号（10、20、30...）可能丢失首位变成单数字（0、0、0...）
                # 通用检测：当前序号是否等于 (前表最后序号+1) 的个位数
                # 例如：前表最后=9，(9+1)%10=0，当前序号0 → 可能是10解析错误
                # 例如：前表最后=49，(49+1)%10=0，当前序号0 → 可能是50解析错误
                if current_table_last_field_no:
                    expected_next_no = current_table_last_field_no + 1
                    expected_digit = expected_next_no % 10  # 取个位数
                    if first_field_no == expected_digit and first_field_no < 10:
                        if DEBUG: print(f"  条件3: 序号个位数匹配(前表{current_table_last_field_no}→期望{expected_next_no}→实际{first_field_no})，返回True")
                        return True

            except:
                pass

        # 如果第一行是表头，检查第二行（数据行）
        if table and len(table) > 1:
            data_row = table[1]  # 第二行是数据行
            if data_row and len(data_row) > 0 and data_row[0]:
                try:
                    first_field_no = int(str(data_row[0]).strip())
                    if DEBUG: print(f"  条件3(有表头): first_field_no={first_field_no}")

                    # 序号为1：明确是新表
                    if first_field_no == 1:
                        if DEBUG: print("  条件3: 字段序号=1，返回False（新表）")
                        return False

                    # 【通用修复】序号个位数匹配检测
                    if current_table_last_field_no:
                        expected_next_no = current_table_last_field_no + 1
                        expected_digit = expected_next_no % 10
                        if first_field_no == expected_digit and first_field_no < 10:
                            if DEBUG: print(f"  条件3: 序号个位数匹配(前表{current_table_last_field_no}→期望{expected_next_no}→实际{first_field_no})，返回True")
                            return True

                    # 序号与前表连续：继续检测其他条件
                    if current_table_last_field_no:
                        if first_field_no == current_table_last_field_no + 1:
                            if DEBUG: print(f"  条件3: 序号连续({current_table_last_field_no}->{first_field_no})，继续检测")
                        elif first_field_no > current_table_last_field_no + 10:
                            if DEBUG: print(f"  条件3: 序号跳跃过大({current_table_last_field_no}->{first_field_no})，返回False")
                            return False
                except Exception as e:
                    if DEBUG: print(f"  条件3: 异常 {e}")
                    pass
            else:
                if DEBUG: print("  条件3: 无数据行，跳过")

        # 条件4：表头相似性检测
        # 续表的表头可能被简化或合并，但核心列名应该相同
        if current_table_headers:
            # 提取当前表的核心表头（去除空值）
            current_headers_clean = [h for h in current_table_headers if h and h.strip()]
            first_row_clean = [c for c in first_row if c and c.strip()]
            if DEBUG:
                print(f"  条件4: current_headers_clean={current_headers_clean}")
                print(f"  条件4: first_row_clean={first_row_clean}")

            # 如果表头完全相同，肯定是续表
            if current_headers_clean == first_row_clean:
                if DEBUG: print("  条件4: 表头完全相同，返回True")
                return True

            # 如果表头部分相同（前几列），也可能是续表
            min_len = min(len(current_headers_clean), len(first_row_clean))
            if min_len >= 3:
                matches = sum(1 for k in range(min_len)
                             if current_headers_clean[k].lower() == first_row_clean[k].lower())
                if matches >= min_len * 0.5:  # 50%以上匹配
                    if DEBUG: print(f"  条件4: 表头部分匹配({matches}/{min_len})，返回True")
                    return True
            if DEBUG: print(f"  条件4: 表头不匹配，继续")

        # 条件5：字段序号连续性检测
        # 如果前一个表最后字段序号是N，当前表第一个字段序号是N+1，则是续表
        if current_table_last_field_no and table and len(table) > 1:
            try:
                first_field_no_new = int(str(table[1][0]).strip())
                if DEBUG: print(f"  条件5: first_field_no_new={first_field_no_new}, last={current_table_last_field_no}")
                # 序号连续：当前表起始序号应该等于前一个表的最后序号+1
                if first_field_no_new == current_table_last_field_no + 1:
                    if DEBUG: print("  条件5: 序号连续，返回True")
                    return True
            except:
                pass

        # 条件6：表头不包含字段关键字，但第一行数据是字段序号
        first_cell = first_row[0] if first_row else ''
        if DEBUG: print(f"  条件6: first_cell={first_cell}, isdigit={first_cell.isdigit()}")
        if first_cell.isdigit() and not self._is_field_table(first_row_text, field_header_keywords):
            # 还需要检查序号是否连续
            if table and len(table) > 1 and table[1] and table[1][0]:
                try:
                    first_field_no = int(str(table[1][0]).strip())
                    if first_field_no == 1:
                        if DEBUG: print("  条件6: 字段序号=1，返回False")
                        return False
                    if current_table_last_field_no and first_field_no == current_table_last_field_no + 1:
                        if DEBUG: print("  条件6: 序号连续，返回True")
                        return True
                except:
                    pass

        # 条件7：特殊续表格式检测
        # 有些PDF续表表头会显示为"XXX（续）"或只有部分列名
        first_row_str = ' '.join(first_row)
        if '续' in first_row_str or '（续）' in first_row_str:
            if DEBUG: print("  条件7: 包含续表标记，返回True")
            return True

        if DEBUG: print("  最终: 返回False")
        return False

    def _fallback_table_title_enhanced(self, table, table_name_map, table_prefixes,
                                        current_table_title, page_idx):
        """增强的备用表名提取方法"""

        # 方法1：从表格内容中查找表代码
        for row in table[:5]:
            for cell in row:
                if cell:
                    cell_text = str(cell).strip()
                    # 查找表代码模式
                    for prefix in table_prefixes:
                        pattern = rf'({prefix}[A-Z0-9_]+)'
                        match = re.search(pattern, cell_text)
                        if match:
                            code = match.group(1)
                            # 如果找到表代码，查找对应的中文表名
                            if code in table_name_map:
                                return f"{code}（{table_name_map[code]}）"
                            return code

        # 方法2：从表格第一行数据中查找（有时表名在数据行）
        if len(table) > 1 and table[1]:
            for cell in table[1]:
                if cell:
                    cell_text = str(cell).strip()
                    for prefix in table_prefixes:
                        pattern = rf'({prefix}[A-Z0-9_]+)'
                        match = re.search(pattern, cell_text)
                        if match:
                            code = match.group(1)
                            if code in table_name_map:
                                return f"{code}（{table_name_map[code]}）"
                            return code

        # 方法3：如果页面文本中有表名但未被提取，使用前一个表名
        # 这通常发生在续表情况下
        if current_table_title:
            return None  # 返回None表示应该作为续表处理

        # 方法4：返回None，让主流程决定是否作为续表
        return None

    def _extract_table_names_from_pdf_text(self, page_text, table_prefixes, table_name_map):
        """从PDF文本中提取表名映射"""
        patterns = [
            # 格式1：章节编号 + 表代码(中文表名)
            (r'\d+\.\d+\.?\s*([A-Z_]+)\s*[\(（]([^）\)]+)[\)）]', 'code_first'),
            # 格式2：章节编号 + 中文表名（表代码）
            (r'\d+\.\d+(?:\.\d+)?\s*([^\（]+)\（([A-Za-z_]+)\）', 'name_first'),
            # 格式3：纯表代码(中文表名)
            (r'([A-Z_]+)\s*[\(（]([^）\)]+)[\)）]', 'code_first'),
            # 格式4：章节编号 + 中文表名 + 表代码，目录行后面可能带点线和页码
            (r'\d+\.\d+(?:\.\d+)?\s+([^.\n]+?)\s+([A-Za-z][A-Za-z0-9_]+)(?:\s*[\.\-]+|\s*$)', 'name_first'),
        ]

        for pattern, mode in patterns:
            matches = re.findall(pattern, page_text)
            for match in matches:
                if len(match) == 2:
                    if mode == 'name_first':
                        name = match[0].strip()
                        code = match[1].strip()
                    else:
                        code = match[0].strip()
                        name = match[1].strip()
                    # 判断哪个是表代码，哪个是中文表名
                    if self._is_valid_table_code_candidate(code, table_prefixes):
                        if len(name) > 3 and code not in table_name_map:
                            table_name_map[code] = name
                    elif self._is_valid_table_code_candidate(name, table_prefixes):
                        if len(code) > 3 and name not in table_name_map:
                            table_name_map[name] = code

    def _extract_catalog_table_mappings_from_pdf_text(self, page_text, table_prefixes, table_name_map, table_physical_map):
        """Extract catalog rows like: MD_01YP 药品目录 CDR_DICT_YPML."""
        for raw_line in (page_text or '').splitlines():
            line = ' '.join(str(raw_line).strip().split())
            if not line:
                continue
            match = re.match(r'^([A-Z][A-Z0-9_]+)\s+(.+?)\s+(CDR_[A-Z0-9_]+)\s*$', line)
            if not match:
                continue

            logical_code, chinese_name, physical_code = match.groups()
            if not self._matches_any_prefix(logical_code, table_prefixes):
                continue

            table_name_map.setdefault(logical_code, chinese_name.strip())
            physical_codes = table_physical_map.setdefault(logical_code, [])
            if physical_code not in physical_codes:
                physical_codes.append(physical_code)

    def _page_has_later_table_title_after_table_start(self, page_text, table, table_prefixes):
        """Return True if a page title appears after the leading table text."""
        if not page_text or not table:
            return False

        first_cell = ''
        for row in table[:2]:
            for cell in row or []:
                if cell:
                    first_cell = str(cell).strip().splitlines()[0].strip()
                    break
            if first_cell:
                break

        if not first_cell:
            return False

        table_pos = page_text.find(first_cell)
        if table_pos < 0:
            return False

        title_patterns = [
            r'[IVX]+\.\d+\s*表\s*\(([A-Z0-9_]+)\)',
            r'[IVX]+\.\d+\.\d+\s*表\s*<\(([A-Z0-9_]+)\)',
            r'\d+\.\d+\.?\s*([A-Z_][A-Z0-9_]+)\s*[（(]',
            r'\d+\.\d+(?:\.\d+)?\s+.+?\s+([A-Za-z][A-Za-z0-9_]+)(?:\s|$)',
        ]
        title_positions = []
        for pattern in title_patterns:
            for match in re.finditer(pattern, page_text):
                code = match.group(1)
                if self._is_valid_table_code_candidate(code, table_prefixes):
                    title_positions.append(match.start())

        return bool(title_positions and min(title_positions) > table_pos)

    def _format_pdf_table_title(self, table_code, chinese_name, table_name_map, table_physical_map=None):
        """Format a PDF table title, adding a physical table code when unambiguous."""
        table_code = str(table_code or '').strip()
        chinese_name = str(chinese_name or '').strip()
        if not chinese_name and table_code in table_name_map:
            chinese_name = table_name_map[table_code]

        suffix = ''
        physical_codes = (table_physical_map or {}).get(table_code, [])
        if len(physical_codes) == 1:
            suffix = f" / {physical_codes[0]}"

        if chinese_name:
            return f"{table_code}（{chinese_name}{suffix}）"
        return table_code

    def _find_pdf_table_start_pos(self, page_text, table, start_pos=0):
        """Find the first likely text position of a parsed table on the page."""
        if not page_text or not table:
            return -1

        candidates = []
        first_row = table[0] if table else []
        first_row_cells = [
            str(cell).strip().splitlines()[0].strip()
            for cell in (first_row or [])
            if cell and str(cell).strip()
        ]
        if len(first_row_cells) >= 3:
            candidates.append(' '.join(first_row_cells[:3]))

        for row in table[:2]:
            for cell in row or []:
                if cell:
                    text = str(cell).strip().splitlines()[0].strip()
                    if text:
                        candidates.append(text)
            if candidates:
                break

        for text in candidates:
            pos = page_text.find(text, max(0, start_pos))
            if pos >= 0:
                return pos
        return -1

    def _extract_pdf_table_title(self, page_text, table_name_map, table_prefixes, current_table_title, table_physical_map=None, before_pos=None):
        """从PDF页面文本中提取表名标题"""
        # 跳过目录页特征
        toc_pattern = r'\d+\.\d+(?:\.\d+)?\s*[^\（]*\（[A-Za-z_]+\）\s*[\.\.\.\.\－\-]+\s*\d+'

        patterns = [
            # 格式1：嘉禾格式 - 数字编号 + 表代码（中文说明）如：1. JHCDR_SYN_CLIENT_CONFIG（同步客户端显示配置）
            (r'(\d+)\.\s*([A-Za-z_][A-Za-z0-9_]+)\s*[（(]([^）)]+)[）)]', 'jiahe'),
            # 格式2：章节编号 + 表代码(中文表名) - 如：1.1. BIS_PATIENT_INFO(用血患者最新信息表)
            (r'\d+\.\d+\.?\s*([A-Z_]+)\s*[（(]([^）\)]+)[）)]', 'code_first'),
            # 格式3：章节编号 + 中文表名（表代码）- 如：2.1.1 住院病案首页（TB_CIS_EMR_DIAGNOSIS）
            (r'\d+\.\d+(?:\.\d+)?\s*([^\（]+)\（([A-Za-z_]+)\）', 'name_first'),
            # 格式4：罗马数字编号格式 - 如：II.1 表 (DOM_00)公共字段
            (r'[IVX]+\.\d+\s*表\s*\(([A-Z0-9_]+)\)([^<\n]+)', 'code_first'),
            # 格式5：章节编号 + 中文表名 + 表代码 - 如：1.3 申请信息列表 ApplyInfoList
            (r'\d+\.\d+(?:\.\d+)?\s+([^.\n]+?)\s+([A-Za-z][A-Za-z0-9_]+)(?:\s|$)', 'name_first'),
            # 格式6：纯表名（中文说明）- 如：diagnosis（病人诊断表）或 bed_rec（床位字典）
            (r'([A-Za-z_][A-Za-z0-9_]+)\s*[（(]([^）)]+)[）)]', 'pure'),
        ]

        candidates = []

        for pattern, mode in patterns:
            for m in re.finditer(pattern, page_text):
                if before_pos is not None and before_pos >= 0 and m.start() > before_pos:
                    continue

                # 跳过目录条目（后面跟着连续点号和页码）
                following_text = page_text[m.end():m.end()+20] if m.end() + 20 < len(page_text) else ''
                if re.match(r'\s*[\.\.\.\.\-\-]+\s*\d+', following_text):
                    continue

                # 根据模式提取表代码和中文表名
                if mode == 'jiahe':
                    table_code = m.group(2).strip()
                    chinese_name = m.group(3).strip()
                elif mode == 'pure':
                    table_code = m.group(1).strip()
                    chinese_name = m.group(2).strip()
                elif mode == 'code_first':
                    table_code = m.group(1).strip()
                    chinese_name = m.group(2).strip() if m.lastindex >= 2 else ''
                else:
                    chinese_name = m.group(1).strip()
                    table_code = m.group(2).strip() if m.lastindex >= 2 else ''

                # 检查表代码有效性（长度>=3，且不是纯数字）
                if len(table_code) < 3 or table_code.isdigit():
                    continue

                if self._is_sql_data_type_token(table_code):
                    continue

                # 检查是否匹配已知前缀，或者是有效的表名格式
                is_valid_prefix = self._matches_any_prefix(table_code, table_prefixes)
                is_valid_table_name = self._is_valid_table_code_candidate(table_code, table_prefixes)

                if is_valid_prefix or is_valid_table_name:
                    if chinese_name and len(chinese_name) >= 3:
                        candidates.append((
                            m.start(),
                            self._format_pdf_table_title(table_code, chinese_name, table_name_map, table_physical_map)
                        ))
                    elif table_code in table_name_map:
                        candidates.append((
                            m.start(),
                            self._format_pdf_table_title(table_code, table_name_map[table_code], table_name_map, table_physical_map)
                        ))
                    elif is_valid_prefix:
                        candidates.append((m.start(), table_code))

        if candidates:
            if before_pos is not None and before_pos >= 0:
                return max(candidates, key=lambda item: item[0])[1]
            return min(candidates, key=lambda item: item[0])[1]

        return None

    def _is_sql_data_type_token(self, token):
        """Return True when a candidate table code is actually a SQL data type."""
        normalized = str(token or '').strip().lower()
        return normalized in {
            'bigint', 'binary', 'bit', 'blob', 'bool', 'boolean', 'char',
            'clob', 'date', 'datetime', 'decimal', 'double', 'float', 'int',
            'integer', 'json', 'longtext', 'mediumint', 'nchar', 'numeric',
            'nvarchar', 'real', 'smallint', 'text', 'time', 'timestamp',
            'tinyint', 'uniqueidentifier', 'varbinary', 'varchar', 'xml',
        }

    def _is_valid_table_code_candidate(self, code, prefixes):
        """Return True for common physical/logical table code shapes."""
        code = str(code or '').strip()
        if len(code) < 3 or code.isdigit() or self._is_sql_data_type_token(code):
            return False
        if self._matches_any_prefix(code, prefixes):
            return True
        if '_' in code:
            return True
        if code.isupper() or code.islower():
            return len(code) >= 4
        return bool(re.search(r'[A-Z]', code) and re.search(r'[a-z]', code))

    def _matches_any_prefix(self, code, prefixes):
        """检查表代码是否匹配任何前缀"""
        for prefix in prefixes:
            if code.startswith(prefix):
                return True
        return False

    def _convert_txt(self, input_path: Path, output_path: Path):
        """转换TXT文档"""
        md_lines = []
        title = input_path.stem
        md_lines.append(f"# {title}\n")
        md_lines.append(f"> 文档转换自: {input_path.name}\n")

        with open(str(input_path), 'r', encoding='utf-8', errors='ignore') as f:
            content = f.read()

        lines = content.strip().split('\n')

        if len(lines) > 1:
            first_line = lines[0]
            delimiter = None

            if ',' in first_line and first_line.count(',') == lines[1].count(','):
                delimiter = ','
            elif '\t' in first_line and first_line.count('\t') == lines[1].count('\t'):
                delimiter = '\t'

            if delimiter:
                md_lines.append("\n## 数据内容\n")
                headers = [h.strip().replace('|', r'\|') for h in lines[0].split(delimiter)]
                md_lines.append("| " + " | ".join(headers) + " |")
                md_lines.append("| " + " | ".join(["---"] * len(headers)) + " |")

                for line in lines[1:101]:
                    values = [v.strip().replace('|', r'\|') for v in line.split(delimiter)]
                    md_lines.append("| " + " | ".join(values) + " |")

                if len(lines) > 101:
                    md_lines.append(f"\n*...仅显示前100行，共{len(lines)}行*\n")
            else:
                md_lines.append("\n## 内容\n\n")
                md_lines.append("```\n")
                md_lines.append(content)
                md_lines.append("\n```\n")

        self._write_file(output_path, md_lines)

    def _convert_sql(self, input_path: Path, output_path: Path):
        """转换SQL文件"""
        md_lines = []
        title = input_path.stem
        md_lines.append(f"# {title}\n")
        md_lines.append(f"> SQL脚本转换自: {input_path.name}\n")

        with open(str(input_path), 'r', encoding='utf-8', errors='ignore') as f:
            content = f.read()

        pattern = r'CREATE\s+TABLE\s+(?:IF\s+NOT\s+EXISTS\s+)?[\"\']?(\w+)[\"\']?\s*\(([\s\S]*?)\);'
        matches = re.findall(pattern, content, re.IGNORECASE)

        if matches:
            md_lines.append("\n## 表结构\n")

            for table_name, columns_def in matches:
                md_lines.append(f"\n### {table_name}\n")
                columns = self._parse_sql_columns(columns_def)

                md_lines.append("| 序号 | 字段名 | 数据类型 | 约束 | 说明 |")
                md_lines.append("| --- | --- | --- | --- | --- |")

                for i, col in enumerate(columns, 1):
                    constraint = ""
                    if 'PRIMARY' in col['modifiers'].upper() or 'PK' in col['modifiers'].upper():
                        constraint = "主键"
                    elif 'NOT NULL' in col['modifiers'].upper():
                        constraint = "非空"
                    elif 'UNIQUE' in col['modifiers'].upper():
                        constraint = "唯一"

                    md_lines.append(f"| {i} | {col['name']} | {col['type']} | {constraint} | {col['comment']} |")

                md_lines.append(f"\n**共 {len(columns)} 个字段**\n")
        else:
            md_lines.append("\n## SQL内容\n\n")
            md_lines.append("```sql\n")
            md_lines.append(content)
            md_lines.append("\n```\n")

        self._write_file(output_path, md_lines)

    def _parse_sql_columns(self, columns_def: str) -> list:
        """解析SQL字段定义"""
        columns = []
        lines = columns_def.strip().split('\n')

        for line in lines:
            line = line.strip()
            if not line or line.startswith('--') or line.startswith('/*'):
                continue

            if line.endswith(','):
                line = line[:-1]

            parts = line.split()

            if len(parts) >= 2:
                col_name = parts[0].strip('"\'`')
                col_type = parts[1]
                modifiers = ' '.join(parts[2:]) if len(parts) > 2 else ''

                comment = ""
                comment_match = re.search(r"COMMENT\s+[\"\'](.*?)[\"\']", modifiers, re.IGNORECASE)
                if comment_match:
                    comment = comment_match.group(1)

                columns.append({
                    'name': col_name,
                    'type': col_type,
                    'modifiers': modifiers,
                    'comment': comment
                })

        return columns

    def _write_file(self, output_path: Path, md_lines: list):
        """写入MD文件"""
        with open(str(output_path), 'w', encoding='utf-8') as f:
            f.write('\n'.join(md_lines))


def create_default_config_file(config_path):
    """创建默认配置文件"""
    config = PDFConfig()
    config.save_to_file(config_path)
    print(f"✅ 已创建默认配置文件: {config_path}")


def main():
    parser = argparse.ArgumentParser(description='文件转Markdown格式工具 - 通用版本')
    parser.add_argument('--input', '-i', help='输入文件路径')
    parser.add_argument('--output', '-o', help='输出MD文件路径（可选）')
    parser.add_argument('--config', '-c', help='PDF配置文件路径（JSON格式，可选）')
    parser.add_argument('--create-config', help='创建默认配置文件到指定路径')

    args = parser.parse_args()

    if args.create_config:
        create_default_config_file(args.create_config)
        return

    if not args.input:
        parser.error("转换模式需要提供 --input 参数")

    pdf_config = PDFConfig()
    if args.config:
        pdf_config.load_from_file(args.config)

    converter = FileToMdConverter(pdf_config)
    converter.convert(args.input, args.output)


if __name__ == '__main__':
    main()
