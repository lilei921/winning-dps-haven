#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""
SQL字段映射生成器 - 通用版

根据源表和目标表 Word 表结构文档生成 SELECT 映射 SQL。
保留核心含义校验，避免名称字段误匹配到含义不同的字段。
"""

import docx
import sys
import io
import re
import argparse

sys.stdout = io.TextIOWrapper(sys.stdout.buffer, encoding='utf-8')

# ===== 拼音对照表（保留之前高映射率的规则）=====
PINYIN_COMMON = {
    # 个人信息（通用）
    'xm': '姓名', 'name': '姓名',
    'xb': '性别', 'gender': '性别',
    'nl': '年龄', 'age': '年龄',
    'dh': '电话', 'phone': '电话',
    'dz': '地址', 'address': '地址',
    'sj': '时间', 'time': '时间', 'rq': '日期', 'date': '日期',
    'bm': '编码', 'code': '代码', 'dm': '代码',
    'mc': '名称',
    'bz': '标志', 'flag': '标志',
    'h': '号', 'no': '编号', 'num': '数量',
    'id': '标识', 'sn': '序号',
    # 医疗业务
    'ks': '科室', 'dept': '科室',
    'ys': '医生', 'doctor': '医生',
    'ry': '入院', 'cy': '出院',
    'bah': '病案号', 'zyh': '住院号',
    'sfz': '身份证', 'idcard': '身份证',
    'csrq': '出生日期', 'dob': '出生日期',
    'jg': '籍贯', 'csd': '出生地',
    'gj': '国籍', 'mz': '民族', 'hyzk': '婚姻',
    'zy': '职业', 'occupation': '职业',
    'dw': '单位', 'gzdw': '工作单位',
    'lxr': '联系人', 'lxrdh': '联系人电话',
    'yljg': '医疗机构', 'hospital': '医院',
    'jzlsh': '就诊流水号', 'visit': '就诊',
    'xgbz': '修改标志', 'jlzt': '记录状态',
    'sjscsj': '数据上传时间', 'jlscsj': '接收时间',
    'ywscsj': '数据生成时间', 'gxrq': '更新时间',
    # 诊断相关
    'zd': '诊断', 'jb': '疾病',
    'zdlx': '诊断类型', 'zdlb': '诊断类别',
    'zdmc': '诊断名称', 'zddm': '诊断代码',
    # 手术相关
    'ss': '手术', 'cz': '操作',
    'sscz': '手术操作', 'ssmc': '手术名称', 'ssdm': '手术代码',
    'sskssj': '手术开始', 'ssjssj': '手术结束',
    'zdys': '主刀医生', 'zys': '主刀',
    'dys': '第一助手', 'des': '第二助手',
    # 麻醉相关
    'mz': '麻醉',
    'mzfs': '麻醉方式', 'mzff': '麻醉方法',
    'mjys': '麻醉医师', 'mzys': '麻醉医生',
    # 其他
    'bl': '病理',
    'bq': '病区', 'bf': '病房',
    'ch': '床号',
    'rybq': '入院病情',
    'zg': '转归',
    'zl': '治疗',
    'sq': '术前',
    'sh': '术后',
    'qk': '切口',
    'yh': '愈合',
    'bfz': '并发症',
    'gr': '感染',
    'wc': '微创',
    'zcbz': '主要手术',
}

# ===== 含义相近的交叉映射（特殊规则）=====
MEANING_CROSS_MAP = {
    'jlzt': ['xgbz', 'jlzt'],  # 记录状态 ↔ 修改标志
    'xgbz': ['jlzt', 'xgbz'],
    'sjscsj': ['jlscsj', 'sjscsj', 'ywscsj'],  # 数据上传时间 ↔ 接收时间 ↔ 数据生成时间
    'jlscsj': ['sjscsj', 'jlscsj', 'ywscsj', 'gxrq'],
    'ywscsj': ['sjscsj', 'jlscsj', 'ywscsj', 'gxrq'],
    'gxrq': ['ywscsj', 'jlscsj', 'gxrq'],
    'xm': ['xm', 'hzxm', 'name'],  # 姓名 ↔ 患者姓名
    'hzxm': ['xm', 'hzxm'],
    'mzysmc': ['mjysxm', 'mzysmc'],  # 麻醉医生名称 ↔ 麻醉医师姓名
    'mzysmc_bz': ['mjysxm', 'mzysmc_bz'],  # 标准麻醉医生名称
    'zdlb': ['zdlxqf', 'zdlxdm', 'zdlb'],  # 诊断类别 ↔ 诊断类型区分/诊断类型
    'zdlbmc': ['zdlxqf', 'zdlxdm', 'zdlbmc'],
    'zcbz': ['zcbz'],  # 主次标志 ↔ 主要手术标志
    '主次标志': ['zcbz', '主次标志'],  # 中文字段名匹配
    'sjqybz': ['xgbz', 'sjqybz'],  # 数据迁移标志 ↔ 修改标志
    '数据迁移标志': ['xgbz', '数据迁移标志'],
}

SUFFIX_MAP = {
    '_dm': '_code', '_mc': '_name', '_bz': '_flag',
    '_cd': '_code', '_nm': '_name',
    'dm': 'code', 'mc': 'name', 'bz': 'flag',
}

# ===== 核心含义关键词 =====
CORE_MEANINGS = [
    '手术', '诊断', '麻醉', '医生', '护士', '科室', '入院', '出院',
    '患者', '病历', '病案', '病理', '血型', '费用', '时间', '地址', '电话',
    '身份证', '住院', '国籍', '民族', '婚姻', '职业', '单位', '姓名',
    '主治', '主任', '住院医', '责任', '质控', '进修', '实习', '副',
    '助手', '切口', '愈合', '等级', '并发症', '感染', '微创', '标志',
    '肿瘤', '转归', '疾病', '操作', '方式', '反应', '术前', '术后',
    '途径', '类型', '类别', '病区', '病房', '病床', '床号', '流水号',
    '联系电话', '联系', '出生', '籍贯', '工作单位', '年龄', '性别',
    '记录', '状态', '修改', '接收', '更新', '上传', '生成',
    # 标志字段区分关键词
    '主要', '主次', '重返', '择期', '清洁', '异物', '迁移',
]

# ===== 核心含义提取函数 =====
def get_core_meaning(field_desc):
    """从描述中提取核心含义关键词"""
    meanings = []
    for word in CORE_MEANINGS:
        if word in field_desc:
            meanings.append(word)
    return meanings

# ===== 文档解析函数 =====
def parse_doc_tables(filepath, is_source=False):
    """解析文档，提取所有表格及其归属"""
    doc = docx.Document(filepath)

    current_table_type = None
    table_assignments = {}
    table_idx = 0

    for element in doc.element.body:
        if element.tag.endswith('p'):
            text = element.text.strip() if element.text else ''
            if is_source:
                # 源表识别
                if 'TB_CIS_EMR_DIAGNOSIS' in text or '诊断记录' in text or 'DIAGNOSIS' in text:
                    current_table_type = '诊断表'
                elif 'TB_CIS_EMR_OPERAT' in text or '手术记录' in text or 'OPERAT' in text:
                    current_table_type = '手术表'
                elif 'TB_CIS_EMR_ICU' in text or 'ICU' in text or '重症监护' in text:
                    current_table_type = 'ICU表'
                elif re.search(r'(TB_[A-Z_]+|DC_[A-Z_]+)', text):
                    current_table_type = '主表'
            else:
                # 目标表识别
                if 'DOM_' in text or 'MAHP_' in text:
                    if '手术' in text:
                        current_table_type = '手术表'
                    elif '诊断' in text:
                        current_table_type = '诊断表'
                    else:
                        current_table_type = '主表'
                elif '手术表' in text or '手术' in text:
                    current_table_type = '手术表'
                elif '诊断表' in text or '诊断' in text:
                    current_table_type = '诊断表'
                elif '住院病案首页' in text and '手术' not in text and '诊断' not in text:
                    current_table_type = '主表'
        elif element.tag.endswith('tbl'):
            if current_table_type:
                table_assignments[table_idx] = current_table_type
            else:
                table_assignments[table_idx] = '主表'  # 默认归类为主表
            table_idx += 1

    # 提取每个表格的字段
    tables_data = {}
    for idx, ttype in table_assignments.items():
        if idx < len(doc.tables):
            table = doc.tables[idx]
            rows = [[cell.text.strip() for cell in row.cells] for row in table.rows]
            if len(rows) > 0:
                fields = []
                header = rows[0]

                if is_source:
                    # 源表：检查表头确定字段名所在列
                    field_col = 2  # 默认第3列
                    for col_idx, h in enumerate(header):
                        if '字段名' in h or 'FIELD' in h.upper():
                            field_col = col_idx

                    # 从第2行开始解析（跳过标题行）
                    for row in rows[1:]:
                        if len(row) > field_col and row[field_col]:
                            field_name = row[field_col].replace(' ', '').replace('\n', '')
                            field_desc = row[1] if len(row) > 1 else row[0]
                            if field_name and field_name not in ['', 'YLYL1', 'YLYL2']:
                                fields.append({'name': field_name, 'desc': field_desc})
                else:
                    # 目标表：字段名在第1列（第0列）
                    field_col = 0

                    # 检查第一行是否是标题行
                    header_text = ' '.join(header).lower()
                    is_header_row = '代码' in header_text or 'code' in header_text or '数据类型' in header_text or 'varchar' in header_text or '是否必填' in header_text

                    # 如果第一行是标题行，从第二行开始；否则从第一行开始
                    start_row = 1 if is_header_row else 0

                    for row_idx in range(start_row, len(rows)):
                        row = rows[row_idx]
                        if len(row) > field_col and row[field_col]:
                            field_name = row[field_col].replace(' ', '').replace('\n', '')
                            field_desc = row[1] if len(row) > 1 else ''
                            if field_name and field_name not in ['', 'YLYL1', 'YLYL2']:
                                fields.append({'name': field_name, 'desc': field_desc})

                if ttype not in tables_data:
                    tables_data[ttype] = {'fields': [], 'indices': []}
                tables_data[ttype]['fields'].extend(fields)
                tables_data[ttype]['indices'].append(idx)

    return tables_data

# ===== 匹配函数（核心含义校验版）=====
def match_field(target_field, source_fields):
    """匹配字段，增加核心含义校验防止错误映射"""
    tname = target_field['name'].lower().replace('_', '').replace(' ', '')
    tdesc = target_field['desc']
    tmeanings = get_core_meaning(tdesc)

    # 1. 精确匹配（最高优先级）
    for sf in source_fields:
        sname = sf['name'].lower().replace('_', '').replace(' ', '')
        if tname == sname:
            return sf['name'], '精确映射', sf['desc']

    # 2. 含义相近的交叉匹配（特殊规则，跳过核心含义校验）
    for target_key, source_keys in MEANING_CROSS_MAP.items():
        if target_key in tname:
            for sf in source_fields:
                sname = sf['name'].lower().replace('_', '').replace(' ', '')
                for source_key in source_keys:
                    if source_key in sname:
                        # 含义相近的交叉匹配，直接返回
                        return sf['name'], '语义映射', sf['desc'] + '->' + tdesc

    # 2. 后缀转换匹配
    for suffix_src, suffix_tgt in SUFFIX_MAP.items():
        if suffix_src in target_field['name'].lower():
            target_base = target_field['name'].lower().replace(suffix_src, suffix_tgt).replace('_', '')
            for sf in source_fields:
                sname = sf['name'].lower().replace('_', '').replace(' ', '')
                smeanings = get_core_meaning(sf['desc'])
                if target_base == sname:
                    # 核心含义校验：必须有共同的核心含义
                    common_meanings = set(tmeanings) & set(smeanings)
                    if common_meanings or (not tmeanings and not smeanings):
                        return sf['name'], '语义映射', sf['desc'] + '->' + tdesc

    # 3. 拼音对照匹配
    for py, cn in PINYIN_COMMON.items():
        if py in tname or cn in tdesc:
            for sf in source_fields:
                sname = sf['name'].lower().replace('_', '').replace(' ', '')
                sdesc = sf['desc']
                smeanings = get_core_meaning(sdesc)
                if py in sname and cn in sdesc:
                    # 核心含义校验：目标的核心含义必须在源描述中存在
                    common_meanings = set(tmeanings) & set(smeanings)
                    if common_meanings:
                        # 更严格：检查所有目标核心含义是否在源描述中
                        all_target_in_source = True
                        for tm in tmeanings:
                            if tm not in sdesc:
                                all_target_in_source = False
                                break
                        if all_target_in_source:
                            return sf['name'], '语义映射', sdesc + '->' + tdesc

    # 4. 描述完全匹配
    for sf in source_fields:
        sdesc = sf['desc']
        if sdesc and tdesc and sdesc == tdesc:
            return sf['name'], '语义映射', sdesc

    # 5. 无法匹配
    return None, '无法映射', '源表无' + tdesc + '对应字段'

# ===== 主程序 =====
if __name__ == '__main__':
    parser = argparse.ArgumentParser(description='SQL字段映射生成器-通用版')
    parser.add_argument('--source', required=True, help='源表文档路径(.docx)')
    parser.add_argument('--target', required=True, help='目标表文档路径(.docx)')
    parser.add_argument('--output', default='mapping_result.sql', help='输出SQL文件路径')
    args = parser.parse_args()

    source_path = args.source
    target_path = args.target
    output_path = args.output

    source_tables = parse_doc_tables(source_path, is_source=True)
    target_tables = parse_doc_tables(target_path, is_source=False)

    print('=== 字段总数统计 ===')
    print('源表:')
    for ttype, data in source_tables.items():
        print('  {}: {}字段'.format(ttype, len(data['fields'])))
    print('目标表:')
    for ttype, data in target_tables.items():
        print('  {}: {}字段'.format(ttype, len(data['fields'])))

    # ===== 生成映射SQL =====
    output_lines = []
    output_lines.append('-- =============================================================')
    output_lines.append('-- SQL字段映射生成器-通用版')
    output_lines.append('-- 输出类型：SELECT映射SQL')
    output_lines.append('-- =============================================================')

    stats_summary = []

    for ttype in ['诊断表', '手术表', '主表']:
        if ttype not in target_tables:
            continue

        target_fields = target_tables[ttype]['fields']
        source_fields = source_tables.get(ttype, {}).get('fields', [])

        # 关联表获取额外字段（诊断表需要主表）
        if ttype == '诊断表':
            source_fields.extend(source_tables.get('主表', {}).get('fields', []))

        # 先遍历所有字段，计算匹配结果和映射数量
        field_results = []
        mapped_count = 0
        for tf in target_fields:
            source_name, match_type, comment = match_field(tf, source_fields)
            field_results.append((tf, source_name, match_type, comment))
            if source_name:
                mapped_count += 1

        # 计算映射率
        total_count = len(target_fields)
        mapping_rate = mapped_count / total_count * 100 if total_count > 0 else 0

        # 生成SQL（包含统计信息）
        sql_lines = []
        sql_lines.append('')
        sql_lines.append('-- =============================================================')
        sql_lines.append('-- {}映射 | 字段: {} | 已映射: {} | 映射率: {:.1f}%'.format(ttype, total_count, mapped_count, mapping_rate))
        sql_lines.append('-- =============================================================')
        sql_lines.append('SELECT')

        for tf, source_name, match_type, comment in field_results:
            if source_name:
                sql_lines.append("    a.{} AS {}, ---{}:{}".format(source_name, tf['name'], match_type, comment))
            else:
                sql_lines.append("    NULL AS {}, ---{}:{}".format(tf['name'], match_type, comment))

        # 移除最后一个逗号
        for i in range(len(sql_lines)-1, -1, -1):
            if sql_lines[i].endswith(','):
                sql_lines[i] = sql_lines[i][:-1]
                break

        # FROM语句
        if ttype == '诊断表':
            sql_lines.append("FROM TB_CIS_EMR_DIAGNOSIS a")
            sql_lines.append("LEFT JOIN TB_CIS_Main b ON a.BAH = b.BAH;")
        elif ttype == '手术表':
            sql_lines.append("FROM TB_CIS_EMR_OPERAT a;")
        else:
            sql_lines.append("FROM TB_CIS_Main a;")

        output_lines.extend(sql_lines)
        stats_summary.append((ttype, total_count, mapped_count, mapping_rate))

    # 添加汇总统计
    output_lines.append('')
    output_lines.append('-- =============================================================')
    output_lines.append('-- 映射统计汇总')
    output_lines.append('-- =============================================================')
    output_lines.append('-- | 目标表 | 字段数 | 已映射 | 映射率 |')
    for ttype, total, mapped, rate in stats_summary:
        output_lines.append('-- | {} | {} | {} | {:.1f}% |'.format(ttype, total, mapped, rate))

    # ===== 写入文件 =====
    with open(output_path, 'w', encoding='utf-8') as f:
        f.write('\n'.join(output_lines))

    print('\n=== 映射统计 ===')
    for ttype, total, mapped, rate in stats_summary:
        print('{}: 目标{}字段, 已映射{}, 映射率{:.1f}%'.format(ttype, total, mapped, rate))
    print('\n文件已保存: {}'.format(output_path))
