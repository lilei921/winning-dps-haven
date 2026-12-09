#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""
SQL映射生成器 - 改进版
功能：
1. 自动识别表格归属
2. 遍历所有字段，不漏字段
3. 自动验证字段数
"""

import docx
import sys
import io
import re

sys.stdout = io.TextIOWrapper(sys.stdout.buffer, encoding='utf-8')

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
                # 源表识别规则
                if 'TB_CIS_EMR_OPERAT' in text or '手术记录' in text:
                    current_table_type = '手术表'
                elif 'TB_CIS_EMR_DIAGNOSIS' in text or '诊断记录' in text:
                    current_table_type = '诊断表'
                elif 'TB_CIS_Main' in text or '中医科病案首页' in text or '主体表' in text:
                    current_table_type = '主表'
                elif 'TB_CIS_EMR_ICU' in text or '重症监护' in text:
                    current_table_type = 'ICU表'
            else:
                # 目标表识别规则
                if '住院病案首页手术表' in text or '手术表' in text:
                    current_table_type = '手术表'
                elif '住院病案首页诊断表' in text or '诊断表' in text:
                    current_table_type = '诊断表'
                elif '住院病案首页' in text and '手术' not in text and '诊断' not in text:
                    current_table_type = '主表'
        elif element.tag.endswith('tbl'):
            if current_table_type:
                table_assignments[table_idx] = current_table_type
            table_idx += 1

    # 提取每个表格的字段
    tables_data = {}
    for idx, ttype in table_assignments.items():
        if idx < len(doc.tables):
            table = doc.tables[idx]
            rows = [[cell.text.strip() for cell in row.cells] for row in table.rows]
            if len(rows) > 1:
                header = rows[0]
                fields = []
                for row in rows[1:]:
                    if len(row) >= 2:
                        if is_source:
                            # 源表：字段名在第3列，描述在第1列
                            if len(row) >= 3 and row[2]:
                                field_name = row[2].replace(' ', '').replace('\n', '')
                                field_desc = row[1]
                            else:
                                continue
                        else:
                            # 目标表：字段名在第1列，描述在第2列
                            field_name = row[0].replace(' ', '').replace('\n', '')
                            field_desc = row[1]

                        # 过滤无效字段
                        if field_name and field_name not in ['', 'YLYL1', 'YLYL2']:
                            fields.append({'name': field_name, 'desc': field_desc, 'table_idx': idx})

                if ttype not in tables_data:
                    tables_data[ttype] = {'fields': [], 'indices': []}
                tables_data[ttype]['fields'].extend(fields)
                tables_data[ttype]['indices'].append(idx)

    return tables_data

# ===== 拼音映射对照表 =====
PINYIN_MAP = {
    'xm': '姓名', 'bah': '病案号', 'zyh': '住院号', 'ch': '床号', 'jzlsh': '就诊流水号',
    'yljgdm': '医疗机构代码', 'yljgmc': '医疗机构名称', 'xbdm': '性别代码', 'xbmc': '性别名称',
    'csrq': '出生日期', 'csny': '出生日期', 'sfz': '身份证', 'lxdh': '联系电话',
    'gjdm': '国籍代码', 'gjmc': '国籍名称', 'mzdm': '民族代码', 'mzmc': '民族名称',
    'hyzkdm': '婚姻状况代码', 'hyzkmc': '婚姻状况名称', 'zybm': '职业类别代码', 'zymc': '职业名称',
    'jg': '籍贯', 'csd': '出生地', 'gzdw': '工作单位', 'gzdwdh': '工作单位电话',
    'gzdwdz': '工作单位地址', 'gzdwyb': '工作单位邮编', 'lxrxm': '联系人姓名', 'lxrdh': '联系人电话',
    'lxrdz': '联系地址', 'rysj': '入院时间', 'cysj': '出院时间', 'ryksbm': '入院科室编码',
    'ryksmc': '入院科室名称', 'cyksbm': '出院科室编码', 'cyksmc': '出院科室名称',
    'rybq': '入院病区', 'cybq': '出院病区', 'zycs': '住院次数', 'nls': '年龄岁', 'nly': '年龄月',
    'kh': '卡号', 'jkkh': '健康卡号', 'blh': '病理号', 'zfy': '总费用', 'xyf': '西药费',
    'kjywf': '抗菌药物费', 'kff': '康复费', 'qtf': '其他费用', 'xsecstz': '新生儿出生体重',
    'xserytz': '新生儿入院体重', 'rylxdm': '入院类型代码', 'rylxmc': '入院类型名称',
    'ylfffs': '医疗付费方式', 'sjscsj': '数据上传时间', 'ywscsj': '数据生成时间',
    'xgbz': '修改标志', 'ssczdm': '手术操作代码', 'ssczmc': '手术操作名称',
    'ssjlbh': '手术记录流水号', 'zyjszlh': '住院就诊流水号', 'zybah': '住院病案号',
    'ssczrq': '手术操作日期', 'ssjbd': '手术级别代码', 'zcbz': '主要手术标志',
    'sszxm': '手术者姓名', 'ssyzxm': '手术医生I助姓名', 'ssezxm': '手术医生II助姓名',
    'ssqkyhdjdm': '手术切口愈合等级代码', 'ssqkyhdjmc': '手术切口愈合等级名称',
    'mzffdm': '麻醉方法代码', 'mzffmc': '麻醉方法名称', 'jbzddm': '疾病诊断代码',
    'jbzdmc': '疾病诊断名称', 'zdlxqf': '诊断类型区分', 'zdlxdm': '诊断类型代码',
    'zyzdbz': '是否主要诊断', 'rybqqkdm': '入院疾病病情代码', 'rybqqkmc': '入院疾病病情名称',
    'ryqkdm': '入院时情况代码', 'ryqkmc': '入院时情况名称', 'zdyjdm': '诊断依据代码',
    'zdyjsm': '诊断依据说明', 'zgzdjy': '最高诊断依据', 'fhcddm': '分化程度代码',
    'fhcdmc': '分化程度名称', 'cyzljgdm': '出院治疗结果代码', 'cyzljgmc': '出院治疗结果名称',
    'zrysgh': '主任医师工号', 'fzrysgh': '副主任医师工号', 'zzrysgh': '主治医师工号',
    'zyrysgh': '住院医师工号', 'sxysgh': '实习医师工号', 'jxysgh': '进修医师工号',
    'bmygh': '编码员工号', 'hkyb': '户口邮编', 'hkdz': '户口地址',
    'hzxm': '患者姓名', 'patid': '患者ID', 'zddm': '诊断代码', 'zdmc': '诊断名称',
    'zdlb': '诊断类别', 'zdlx': '诊断类型', 'zdxh': '诊断序号', 'zgqkdm': '转归情况代码',
    'jlzt': '记录状态', 'jlscsj': '接收时间', 'gxrq': '更新时间',
}

# ===== 字段匹配函数 =====
def match_field(target_field, source_fields):
    """匹配目标字段到源表字段"""
    tname = target_field['name'].lower().replace('_', '').replace(' ', '')
    tdesc = target_field['desc']

    # 1. 精确匹配
    for sf in source_fields:
        sname = sf['name'].lower().replace('_', '').replace(' ', '')
        if tname == sname:
            return sf['name'], '精确映射', tdesc

    # 2. 拼音映射（精确匹配，防止错误映射）
    for sf in source_fields:
        sname = sf['name'].lower().replace('_', '').replace(' ', '')
        sdesc = sf['desc']
        for py, cn in PINYIN_MAP.items():
            # 只在源字段名完全包含拼音缩写时匹配
            if py == sname or sname.startswith(py) or sname.endswith(py):
                # 目标描述必须包含对应中文含义
                if cn in tdesc:
                    # 验证：源描述也应包含相关含义
                    if cn in sdesc or cn.replace('代码', '').replace('名称', '') in sdesc:
                        return sf['name'], '语义映射', sdesc + '->' + tdesc

    # 3. 后缀匹配
    if '_dm' in target_field['name'] or '_code' in target_field['name'].lower():
        for sf in source_fields:
            sname_clean = sf['name'].lower().replace('dm', 'code').replace('_', '')
            if sname_clean == tname:
                return sf['name'], '语义映射', sf['desc'] + '->' + tdesc

    # 4. 描述匹配
    for sf in source_fields:
        sdesc = sf['desc']
        if sdesc and tdesc:
            # 完全匹配
            if sdesc == tdesc:
                return sf['name'], '语义映射', sdesc
            # 关键词匹配
            common_words = ['诊断', '手术', '入院', '出院', '科室', '病案', '姓名', '性别', '年龄', '时间', '日期']
            for word in common_words:
                if word in sdesc and word in tdesc:
                    # 检查是否更精确
                    if sdesc.replace(word, '').strip() == tdesc.replace(word, '').strip():
                        return sf['name'], '语义映射', sdesc + '->' + tdesc

    # 5. 特殊推导映射
    # zdlb -> ZDLXQF (代码)
    if 'zdlb' in tname and 'mc' not in tname and '诊断类别' in tdesc:
        for sf in source_fields:
            if 'ZDLXQF' in sf['name'] or '诊断类型区分' in sf['desc']:
                return sf['name'], '推导映射', 'CASE WHEN值转换(1=中医病名,2=中医证候,3=西医)'

    # zdlbmc -> ZDLXQF (名称)
    if 'zdlbmc' in tname or ('诊断类别' in tdesc and '名称' in tdesc):
        return 'ZDLXQF', '推导映射', 'CASE WHEN输出名称(1->中医病名,2->中医证候,3->西医)'

    # jlzt -> XGBZ
    if 'jlzt' in tname or '记录状态' in tdesc:
        for sf in source_fields:
            if 'XGBZ' in sf['name'] or '修改标志' in sf['desc']:
                return sf['name'], '语义映射', '修改标志->记录状态'

    # jlscsj -> SJSCSJ
    if 'jlscsj' in tname or '接收时间' in tdesc:
        for sf in source_fields:
            if 'SJSCSJ' in sf['name'] or '数据上传时间' in sf['desc']:
                return sf['name'], '语义映射', '数据上传时间->接收时间'

    # gxrq -> YWSCSJ
    if 'gxrq' in tname or '更新时间' in tdesc:
        for sf in source_fields:
            if 'YWSCSJ' in sf['name'] or '数据生成时间' in sf['desc']:
                return sf['name'], '语义映射', '数据生成时间->更新时间'

    # zdxh -> ROW_NUMBER
    if 'zdxh' in tname or '诊断序号' in tdesc:
        return 'ROW_NUMBER()', '计算映射', 'ROW_NUMBER() OVER(PARTITION BY ZYJZLSH ORDER BY ZYZDBZ DESC)'

    # ===== 主表专用映射规则（修正错误匹配）=====
    # 患者姓名 -> XM（姓名）
    if 'hzxm' in tname or '患者姓名' in tdesc:
        for sf in source_fields:
            if 'XM' in sf['name'] and '姓名' in sf['desc']:
                return sf['name'], '语义映射', '姓名->患者姓名'

    # 患者ID -> SFZ（身份证）
    if 'patid' in tname or '患者ID' in tdesc or '患者id' in tdesc:
        for sf in source_fields:
            if 'SFZ' in sf['name'] or '身份证' in sf['desc']:
                return sf['name'], '语义映射', '身份证->患者ID'

    # 医疗机构名称 -> 不应映射到籍贯(JG)，源表可能无名称字段
    if 'yljgmc' in tname or '医疗机构名称' in tdesc:
        for sf in source_fields:
            if 'YLJGMC' in sf['name'] or '医疗机构名称' in sf['desc']:
                return sf['name'], '精确映射', '医疗机构名称'
        # 源表无名称字段时返回NULL，不能用籍贯(JG)
        return None, '无法映射', '源表无医疗机构名称字段'

    # 年龄 -> NLS（年龄岁）
    if 'brnl' in tname or '病人年龄' in tdesc or '年龄' in tdesc:
        for sf in source_fields:
            if 'NLS' in sf['name'] or '年龄岁' in sf['desc']:
                return sf['name'], '语义映射', '年龄岁->病人年龄'

    # 卡号 -> KH
    if 'cardno' in tname or '卡号' in tdesc:
        for sf in source_fields:
            if 'KH' in sf['name'] and '卡号' in sf['desc']:
                return sf['name'], '精确映射', '卡号'

    # 婚姻状况 -> HYZKDM
    if 'hyzk' in tname or '婚姻状况' in tdesc:
        for sf in source_fields:
            if 'HYZKDM' in sf['name'] or '婚姻状况' in sf['desc']:
                return sf['name'], '语义映射', '婚姻状况代码'

    # 国籍 -> GJDM
    if 'gjdm' in tname or '国籍' in tdesc:
        for sf in source_fields:
            if 'GJDM' in sf['name'] and '国籍' in sf['desc']:
                return sf['name'], '精确映射', '国籍代码'
    if 'gjmc' in tname or '国籍名称' in tdesc:
        for sf in source_fields:
            if 'GJMC' in sf['name'] and '国籍' in sf['desc']:
                return sf['name'], '精确映射', '国籍名称'

    # 职业 -> ZYBM/ZYMC
    if 'zydm' in tname or ('职业代码' in tdesc and '诊断' not in tdesc):
        for sf in source_fields:
            if 'ZYBM' in sf['name'] or '职业类别' in sf['desc']:
                return sf['name'], '语义映射', '职业类别代码->职业代码'
    if 'zymc' in tname or ('职业名称' in tdesc and '诊断' not in tdesc):
        for sf in source_fields:
            if 'ZYMC' in sf['name'] or '职业名称' in sf['desc']:
                return sf['name'], '精确映射', '职业名称'

    # 性别 -> XBDM/XBMC
    if 'xbdm' in tname or '性别代码' in tdesc:
        for sf in source_fields:
            if 'XBDM' in sf['name'] or '性别代码' in sf['desc']:
                return sf['name'], '精确映射', '性别代码'
    if 'xbmc' in tname or '性别名称' in tdesc:
        for sf in source_fields:
            if 'XBMC' in sf['name'] or '性别名称' in sf['desc']:
                return sf['name'], '精确映射', '性别名称'

    # 入院途径 -> RYLXDM/RYLXMC
    if 'rytjdm' in tname or '入院途径代码' in tdesc:
        for sf in source_fields:
            if 'RYLXDM' in sf['name'] or '入院类型' in sf['desc']:
                return sf['name'], '语义映射', '入院类型代码->入院途径代码'
    if 'rytjmc' in tname or '入院途径名称' in tdesc:
        for sf in source_fields:
            if 'RYLXMC' in sf['name'] or '入院类型名称' in sf['desc']:
                return sf['name'], '语义映射', '入院类型名称->入院途径名称'

    # 入院科室 -> RYKSBM/RYKSMC
    if 'ryksdm' in tname or '入院科室代码' in tdesc:
        for sf in source_fields:
            if 'RYKSBM' in sf['name'] or '入院科室' in sf['desc']:
                return sf['name'], '语义映射', '入院科室编码->入院科室代码'
    if 'ryksmc' in tname or '入院科室名称' in tdesc:
        for sf in source_fields:
            if 'RYKSMC' in sf['name'] or '入院科室名称' in sf['desc']:
                return sf['name'], '精确映射', '入院科室名称'

    # 出院科室 -> CYKSBM/CYKSMC
    if 'cyksdm' in tname or '出院科室代码' in tdesc:
        for sf in source_fields:
            if 'CYKSBM' in sf['name'] or '出院科室' in sf['desc']:
                return sf['name'], '语义映射', '出院科室编码->出院科室代码'
    if 'cyksmc' in tname or '出院科室名称' in tdesc:
        for sf in source_fields:
            if 'CYKSMC' in sf['name'] or '出院科室名称' in sf['desc']:
                return sf['name'], '精确映射', '出院科室名称'

    # 入院时间 -> RYSJ
    if 'rysj' in tname or '入院时间' in tdesc:
        for sf in source_fields:
            if 'RYSJ' in sf['name'] or '入院日期时间' in sf['desc']:
                return sf['name'], '精确映射', '入院日期时间'

    # 出院时间 -> CYSJ
    if 'cysj' in tname or '出院时间' in tdesc:
        for sf in source_fields:
            if 'CYSJ' in sf['name'] or '出院日期时间' in sf['desc']:
                return sf['name'], '精确映射', '出院日期时间'

    # 病案号 -> BAH
    if 'bah' in tname or '病案号' in tdesc:
        for sf in source_fields:
            if 'BAH' in sf['name'] and '病案号' in sf['desc']:
                return sf['name'], '精确映射', '病案号'

    # 住院号 -> ZYH
    if 'zyh' in tname or '住院号' in tdesc:
        for sf in source_fields:
            if 'ZYH' in sf['name'] or '住院号' in sf['desc']:
                return sf['name'], '精确映射', '住院号'

    # 住院次数 -> ZYCS
    if 'zycs' in tname or '住院次数' in tdesc:
        for sf in source_fields:
            if 'ZYCS' in sf['name'] or '住院次数' in sf['desc']:
                return sf['name'], '精确映射', '住院次数'

    # 工作单位 -> GZDW
    if 'gzdw' in tname or '工作单位' in tdesc:
        for sf in source_fields:
            if 'GZDW' in sf['name'] and '工作单位' in sf['desc']:
                return sf['name'], '精确映射', '工作单位'

    # 联系人电话 -> LXDH
    if 'lxdh' in tname or ('联系电话' in tdesc and '患者' not in tdesc):
        for sf in source_fields:
            if 'LXDH' in sf['name'] and '联系电话' in sf['desc']:
                return sf['name'], '精确映射', '联系电话'

    # 患者联系电话 -> LXDH
    if 'lxdh' in tname or '患者联系电话' in tdesc:
        for sf in source_fields:
            if 'LXDH' in sf['name'] or '联系电话' in sf['desc']:
                return sf['name'], '语义映射', '联系电话->患者联系电话'

    # 主任医师 -> ZRYSGH
    if 'zrysdm' in tname or '主任医师代码' in tdesc:
        for sf in source_fields:
            if 'ZRYSGH' in sf['name'] or '主任医师' in sf['desc']:
                return sf['name'], '语义映射', '主任医师工号->主任医师代码'
    if 'zrysmc' in tname or '主任医师名称' in tdesc:
        for sf in source_fields:
            if 'ZRYSGH' in sf['name'] or '主任医师' in sf['desc']:
                return sf['name'], '语义映射', '主任医师工号->主任医师名称'

    # 副主任医师 -> FZRYSGH
    if 'fzrysdm' in tname or '副主任医师代码' in tdesc:
        for sf in source_fields:
            if 'FZRYSGH' in sf['name'] or '副主任医师' in sf['desc']:
                return sf['name'], '语义映射', '副主任医师工号->副主任医师代码'

    # 西药费 -> XYF
    if 'xyf' in tname or '西药费' in tdesc:
        for sf in source_fields:
            if 'XYF' in sf['name'] or '西药费' in sf['desc']:
                return sf['name'], '精确映射', '西药费'

    # 抗菌药物费 -> KJYWF
    if 'kjywf' in tname or '抗菌药物费' in tdesc:
        for sf in source_fields:
            if 'KJYWF' in sf['name'] or '抗菌药物' in sf['desc']:
                return sf['name'], '语义映射', '抗菌药物费'

    # 总费用 -> ZFY
    if 'zfy' in tname or '总费用' in tdesc or 'zyzfy' in tname:
        for sf in source_fields:
            if 'ZFY' in sf['name'] or '总费用' in sf['desc']:
                return sf['name'], '精确映射', '总费用'

    # 新生儿出生体重 -> XSECSTZ
    if 'xsecstz' in tname or '新生儿出生体重' in tdesc:
        for sf in source_fields:
            if 'XSECSTZ' in sf['name'] or '新生儿出生体重' in sf['desc']:
                return sf['name'], '精确映射', '新生儿出生体重'

    # 新生儿入院体重 -> XSERYTZ
    if 'xserytz' in tname or '新生儿入院体重' in tdesc:
        for sf in source_fields:
            if 'XSERYTZ' in sf['name'] or '新生儿入院体重' in sf['desc']:
                return sf['name'], '精确映射', '新生儿入院体重'

    # ===== 费用字段专用映射规则 =====
    # 总费用 -> ZFY
    if 'zyzfy' in tname or '住院总费用' in tdesc:
        for sf in source_fields:
            if 'ZFY' in sf['name'] or '总费用' in sf['desc']:
                return sf['name'], '精确映射', '总费用'

    # 自费金额 -> ZFJE
    if 'zyzfyzfeije' in tname or '自费金额' in tdesc:
        for sf in source_fields:
            if 'ZFJE' in sf['name'] or '自付金额' in sf['desc']:
                return sf['name'], '语义映射', '自付金额->自费金额'

    # 住院费 -> ZYF
    if 'zyf' in tname or '住院费' in tdesc:
        for sf in source_fields:
            if 'ZYF' in sf['name'] and '住院费' in sf['desc']:
                return sf['name'], '精确映射', '住院费'

    # 诊疗费 -> ZLF
    if 'zlf' in tname or '诊疗费' in tdesc:
        for sf in source_fields:
            if 'ZLF' in sf['name'] or '诊疗费' in sf['desc']:
                return sf['name'], '精确映射', '诊疗费'

    # 治疗费 -> ZHF
    if 'zhf' in tname or '治疗费' in tdesc:
        for sf in source_fields:
            if 'ZHF' in sf['name'] or '治疗费' in sf['desc']:
                return sf['name'], '精确映射', '治疗费'

    # 护理费 -> HLF
    if 'hlf' in tname or '护理费' in tdesc:
        for sf in source_fields:
            if 'HLF' in sf['name'] or '护理费' in sf['desc']:
                return sf['name'], '精确映射', '护理费'

    # 检查费 -> JCF
    if 'jcf' in tname or '检查费' in tdesc:
        for sf in source_fields:
            if 'JCF' in sf['name'] or '检查费' in sf['desc']:
                return sf['name'], '精确映射', '检查费'

    # 化验费 -> HYF
    if 'hyf' in tname or '化验费' in tdesc:
        for sf in source_fields:
            if 'HYF' in sf['name'] or '化验费' in sf['desc']:
                return sf['name'], '精确映射', '化验费'

    # 手术费 -> SSF
    if 'ssf' in tname or '手术费' in tdesc:
        for sf in source_fields:
            if 'SSF' in sf['name'] and '手术费' in sf['desc']:
                return sf['name'], '精确映射', '手术费'

    # 麻醉费 -> MZF
    if 'mzf' in tname or '麻醉费' in tdesc:
        for sf in source_fields:
            if 'MZF' in sf['name'] or '麻醉费' in sf['desc']:
                return sf['name'], '精确映射', '麻醉费'

    # 康复费 -> KFF
    if 'kff' in tname or '康复费' in tdesc:
        for sf in source_fields:
            if 'KFF' in sf['name'] or '康复费' in sf['desc']:
                return sf['name'], '精确映射', '康复费'

    # 输血费 -> SXF
    if 'sxf' in tname or '输血费' in tdesc:
        for sf in source_fields:
            if 'SXF' in sf['name'] and '输血费' in sf['desc']:
                return sf['name'], '精确映射', '输血费'

    # 输氧费 -> SYF
    if 'syf' in tname or '输氧费' in tdesc:
        for sf in source_fields:
            if 'SYF' in sf['name'] and '输氧费' in sf['desc']:
                return sf['name'], '精确映射', '输氧费'

    # 中成药费 -> ZCYF
    if 'zcyf' in tname or '中成药费' in tdesc:
        for sf in source_fields:
            if 'ZCYF' in sf['name'] or '中成药费' in sf['desc']:
                return sf['name'], '精确映射', '中成药费'

    # 中草药费 -> ZCAF
    if 'zcaf' in tname or '中草药费' in tdesc:
        for sf in source_fields:
            if 'ZCAF' in sf['name'] or '中草药费' in sf['desc']:
                return sf['name'], '精确映射', '中草药费'

    # 其他费用 -> QTF
    if 'qtf' in tname or '其他费用' in tdesc:
        for sf in source_fields:
            if 'QTF' in sf['name'] and '其他费用' in sf['desc']:
                return sf['name'], '精确映射', '其他费用'

    # 手术材料费 -> SSCLF
    if 'ssclf' in tname or '手术材料费' in tdesc:
        for sf in source_fields:
            if 'SSCLF' in sf['name'] or '手术材料费' in sf['desc']:
                return sf['name'], '精确映射', '手术材料费'

    # 血费 -> XF
    if 'xf' in tname or '血费' in tdesc:
        for sf in source_fields:
            if 'XF' in sf['name'] and '血费' in sf['desc']:
                return sf['name'], '精确映射', '血费'

    # 一般医疗服务费 -> YLFWF
    if 'ylfwf' in tname or '医疗服务费' in tdesc:
        for sf in source_fields:
            if 'YLFWF' in sf['name'] or '医疗服务费' in sf['desc']:
                return sf['name'], '精确映射', '一般医疗服务费'

    # 一般治疗操作费 -> ZLCZF
    if 'zlczf' in tname or '治疗操作费' in tdesc:
        for sf in source_fields:
            if 'ZLCZF' in sf['name'] or '治疗操作费' in sf['desc']:
                return sf['name'], '精确映射', '一般治疗操作费'

    # 病理诊断费 -> BLZDF
    if 'blzdf' in tname or '病理诊断费' in tdesc:
        for sf in source_fields:
            if 'BLZDF' in sf['name'] or '病理诊断费' in sf['desc']:
                return sf['name'], '精确映射', '病理诊断费'

    # 实验室诊断费 -> SYSZDF
    if 'syszdf' in tname or '实验室诊断费' in tdesc:
        for sf in source_fields:
            if 'SYSZDF' in sf['name'] or '实验室诊断费' in sf['desc']:
                return sf['name'], '精确映射', '实验室诊断费'

    # 影像学诊断费 -> YXXZDF
    if 'yxxzdf' in tname or '影像学诊断费' in tdesc:
        for sf in source_fields:
            if 'YXXZDF' in sf['name'] or '影像学诊断费' in sf['desc']:
                return sf['name'], '精确映射', '影像学诊断费'

    # 临床诊断项目费 -> LCZDXMF
    if 'lczdxmf' in tname or '临床诊断项目费' in tdesc:
        for sf in source_fields:
            if 'LCZDXMF' in sf['name'] or '临床诊断项目费' in sf['desc']:
                return sf['name'], '精确映射', '临床诊断项目费'

    # 手术治疗费 -> SSZLF
    if 'sszlf' in tname or '手术治疗费' in tdesc:
        for sf in source_fields:
            if 'SSZLF' in sf['name'] or '手术治疗费' in sf['desc']:
                return sf['name'], '精确映射', '手术治疗费'

    # 中医治疗费 -> ZYZLF
    if 'zyzlf' in tname or '中医治疗费' in tdesc:
        for sf in source_fields:
            if 'ZYZLF' in sf['name'] or '中医治疗费' in sf['desc']:
                return sf['name'], '精确映射', '中医治疗费'

    # 中医诊断费 -> ZYZDF
    if 'zyzdf' in tname or '中医诊断费' in tdesc:
        for sf in source_fields:
            if 'ZYZDF' in sf['name'] or '中医诊断费' in sf['desc']:
                return sf['name'], '精确映射', '中医诊断费'

    # 中医外治费 -> ZYWZF
    if 'zywzf' in tname or '中医外治费' in tdesc:
        for sf in source_fields:
            if 'ZYWZF' in sf['name'] or '中医外治费' in sf['desc']:
                return sf['name'], '精确映射', '中医外治费'

    # 中医骨伤费 -> ZYGSF
    if 'zygsf' in tname or '中医骨伤费' in tdesc:
        for sf in source_fields:
            if 'ZYGSF' in sf['name'] or '中医骨伤费' in sf['desc']:
                return sf['name'], '精确映射', '中医骨伤费'

    # 中医其他费 -> ZYQTF
    if 'zyqtf' in tname or '中医其他费' in tdesc:
        for sf in source_fields:
            if 'ZYQTF' in sf['name'] or '中医其他费' in sf['desc']:
                return sf['name'], '精确映射', '中医其他费'

    # 抗菌药物费 -> KJYWFY
    if 'kjywf' in tname or 'kjywsyqd' in tname or '抗菌药物' in tdesc:
        for sf in source_fields:
            if 'KJYWFY' in sf['name'] or '抗菌药物' in sf['desc']:
                return sf['name'], '精确映射', '抗菌药物费用'

    # 白蛋白类制品费 -> BDBZPF
    if 'bdblzpf' in tname or '白蛋白类制品费' in tdesc:
        for sf in source_fields:
            if 'BDBZPF' in sf['name'] or '白蛋白类制品费' in sf['desc']:
                return sf['name'], '精确映射', '白蛋白类制品费'

    # 球蛋白类制品费 -> QDBZPF
    if 'qdblzpf' in tname or '球蛋白类制品费' in tdesc:
        for sf in source_fields:
            if 'QDBZPF' in sf['name'] or '球蛋白类制品费' in sf['desc']:
                return sf['name'], '精确映射', '球蛋白类制品费'

    # 床号 -> CH
    if 'ch' in tname or '床号' in tdesc:
        for sf in source_fields:
            if 'CH' in sf['name'] and '床号' in sf['desc']:
                return sf['name'], '精确映射', '床号'

    # ===== 地址相关映射规则 =====
    # 户口地址 -> HKDZ
    if 'hkdz' in tname or '户口地址' in tdesc:
        for sf in source_fields:
            if 'HKDZ' in sf['name'] and '户口地址' in sf['desc']:
                return sf['name'], '精确映射', '户口地址'

    # 户口省代码 -> HKD_SHE_CD
    if 'hkdz_ssdm' in tname or '户口地址_省代码' in tdesc:
        for sf in source_fields:
            if 'HKD_SHE_CD' in sf['name'] or '户口地-省' in sf['desc']:
                return sf['name'], '语义映射', '户口地省代码'
    if 'hkdz_ssmc' in tname or '户口地址_省名称' in tdesc:
        for sf in source_fields:
            if 'HKD_SHE_NM' in sf['name'] or '户口地-省' in sf['desc']:
                return sf['name'], '语义映射', '户口地省名称'

    # 户口市代码 -> HKD_SHI_CD
    if 'hkdz_sqdm' in tname or '户口地址_市代码' in tdesc:
        for sf in source_fields:
            if 'HKD_SHI_CD' in sf['name'] or '户口地-市' in sf['desc']:
                return sf['name'], '语义映射', '户口地市代码'
    if 'hkdz_sqmc' in tname or '户口地址_市名称' in tdesc:
        for sf in source_fields:
            if 'HKD_SHI_NM' in sf['name'] or '户口地-市' in sf['desc']:
                return sf['name'], '语义映射', '户口地市名称'

    # 户口县代码 -> HKD_XIA_CD
    if 'hkdz_xdm' in tname or '户口地址_县代码' in tdesc:
        for sf in source_fields:
            if 'HKD_XIA_CD' in sf['name'] or '户口地-县' in sf['desc']:
                return sf['name'], '语义映射', '户口地县代码'
    if 'hkdz_xmc' in tname or '户口地址_县名称' in tdesc:
        for sf in source_fields:
            if 'HKD_XIA_NM' in sf['name'] or '户口地-县' in sf['desc']:
                return sf['name'], '语义映射', '户口地县名称'

    # 户口乡代码 -> HKD_XNG_CD
    if 'hkdz_xz' in tname or '户口地址_乡' in tdesc:
        for sf in source_fields:
            if 'HKD_XNG_CD' in sf['name'] or '户口地-乡' in sf['desc']:
                return sf['name'], '语义映射', '户口地乡代码'

    # 户口邮编 -> HKYB
    if 'hkyb' in tname or '户口邮编' in tdesc:
        for sf in source_fields:
            if 'HKYB' in sf['name'] or '户口邮编' in sf['desc']:
                return sf['name'], '精确映射', '户口邮编'

    # 籍贯 -> JG
    if 'jgqxdm' in tname or '籍贯区县代码' in tdesc:
        for sf in source_fields:
            if 'JG' in sf['name'] and '籍贯' in sf['desc']:
                return sf['name'], '模糊映射', '籍贯->籍贯区县代码(未拆分)'
    if 'jgssdm' in tname or '籍贯省市代码' in tdesc:
        for sf in source_fields:
            if 'JG' in sf['name'] and '籍贯' in sf['desc']:
                return sf['name'], '模糊映射', '籍贯->籍贯省市代码(未拆分)'

    # 出生地 -> CSD
    if 'csdz' in tname or '出生地址' in tdesc:
        for sf in source_fields:
            if 'CSD' in sf['name'] and '出生地' in sf['desc']:
                return sf['name'], '模糊映射', '出生地->出生地址(未拆分)'

    # 工作单位地址 -> GZDWDZ
    if 'dwdz' in tname or '单位地址' in tdesc:
        for sf in source_fields:
            if 'GZDWDZ' in sf['name'] or '工作单位地址' in sf['desc']:
                return sf['name'], '精确映射', '工作单位地址'

    # 工作单位电话 -> GZDWDH
    if 'dwdh' in tname or '单位电话' in tdesc:
        for sf in source_fields:
            if 'GZDWDH' in sf['name'] or '工作单位电话' in sf['desc']:
                return sf['name'], '精确映射', '工作单位电话'

    # 工作单位邮编 -> GZDWYB
    if 'dwyb' in tname or '单位邮编' in tdesc:
        for sf in source_fields:
            if 'GZDWYB' in sf['name'] or '工作单位邮编' in sf['desc']:
                return sf['name'], '精确映射', '工作单位邮编'

    # 联系人姓名 -> LXRXM
    if 'lxrxm' in tname or '联系人姓名' in tdesc:
        for sf in source_fields:
            if 'LXRXM' in sf['name'] or '联系人姓名' in sf['desc']:
                return sf['name'], '精确映射', '联系人姓名'

    # 联系人电话 -> LXRDH
    if 'lxrdh' in tname or '联系人电话' in tdesc:
        for sf in source_fields:
            if 'LXRDH' in sf['name'] or '联系人电话' in sf['desc']:
                return sf['name'], '精确映射', '联系人电话'

    # 联系人地址 -> LXRDZ
    if 'lxrdz' in tname or '联系人地址' in tdesc:
        for sf in source_fields:
            if 'LXRDZ' in sf['name'] or '联系人地址' in sf['desc']:
                return sf['name'], '精确映射', '联系人地址'

    # 联系人关系 -> LXRGX
    if 'lxgx' in tname or '联系关系' in tdesc:
        for sf in source_fields:
            if 'LXRGX' in sf['name'] or '联系人关系' in sf['desc']:
                return sf['name'], '精确映射', '联系人关系'

    # ===== 居住地址(JZD)相关映射规则 =====
    # 居住地址 -> JZD
    if 'jzdz' in tname and '_' not in tname or '居住地址' in tdesc and '_' not in tdesc:
        for sf in source_fields:
            if 'JZD' in sf['name'] and '居住地' in sf['desc']:
                return sf['name'], '精确映射', '居住地'

    # 居住地址_省代码 -> JZD_SHE_CD
    if 'jzdz_ssdm' in tname or '居住地址_省代码' in tdesc:
        for sf in source_fields:
            if 'JZD_SHE_CD' in sf['name'] or '居住地-省' in sf['desc']:
                return sf['name'], '语义映射', '居住地省代码'
    if 'jzdz_ssmc' in tname or '居住地址_省名称' in tdesc:
        for sf in source_fields:
            if 'JZD_SHE_NM' in sf['name'] or '居住地-省' in sf['desc']:
                return sf['name'], '语义映射', '居住地省名称'

    # 居住地址_市代码 -> JZD_SHI_CD
    if 'jzdz_sqdm' in tname or '居住地址_市代码' in tdesc:
        for sf in source_fields:
            if 'JZD_SHI_CD' in sf['name'] or '居住地-市' in sf['desc']:
                return sf['name'], '语义映射', '居住地市代码'
    if 'jzdz_sqmc' in tname or '居住地址_市名称' in tdesc:
        for sf in source_fields:
            if 'JZD_SHI_NM' in sf['name'] or '居住地-市' in sf['desc']:
                return sf['name'], '语义映射', '居住地市名称'

    # 居住地址_县代码 -> JZD_XIA_CD
    if 'jzdz_xdm' in tname or '居住地址_县代码' in tdesc:
        for sf in source_fields:
            if 'JZD_XIA_CD' in sf['name'] or '居住地-县' in sf['desc']:
                return sf['name'], '语义映射', '居住地县代码'
    if 'jzdz_xmc' in tname or '居住地址_县名称' in tdesc:
        for sf in source_fields:
            if 'JZD_XIA_NM' in sf['name'] or '居住地-县' in sf['desc']:
                return sf['name'], '语义映射', '居住地县名称'

    # 居住地址_乡代码 -> JZD_XNG_CD
    if 'jzdz_xz' in tname or '居住地址_乡' in tdesc:
        for sf in source_fields:
            if 'JZD_XNG_CD' in sf['name'] or '居住地-乡' in sf['desc']:
                return sf['name'], '语义映射', '居住地乡代码'

    # 居住地址_村 -> JZD_CUN
    if 'jzdz_c' in tname or '居住地址_村' in tdesc:
        for sf in source_fields:
            if 'JZD_CUN' in sf['name'] or '居住地-村' in sf['desc']:
                return sf['name'], '语义映射', '居住地村'

    # 居住地址_门牌号 -> JZD_MPH
    if 'jzdz_mphm' in tname or '居住地址_门牌' in tdesc:
        for sf in source_fields:
            if 'JZD_MPH' in sf['name'] or '居住地-门牌' in sf['desc']:
                return sf['name'], '语义映射', '居住地门牌号'

    # ===== 病区相关映射规则 =====
    # 入院病区 -> RYBQ
    if 'rybq' in tname or '入院病区' in tdesc:
        for sf in source_fields:
            if 'RYBQ' in sf['name'] or '入院病区' in sf['desc']:
                return sf['name'], '精确映射', '入院病区'
    if 'rybf' in tname or '入院病房' in tdesc:
        for sf in source_fields:
            if 'RYBQ' in sf['name'] or '入院病区' in sf['desc']:
                return sf['name'], '语义映射', '入院病区->入院病房'

    # 出院病区 -> CYBQ
    if 'cybq' in tname or '出院病区' in tdesc:
        for sf in source_fields:
            if 'CYBQ' in sf['name'] or '出院病区' in sf['desc']:
                return sf['name'], '精确映射', '出院病区'
    if 'cybf' in tname or '出院病房' in tdesc:
        for sf in source_fields:
            if 'CYBF' in sf['name'] or '出院病房' in sf['desc']:
                return sf['name'], '精确映射', '出院病房'
    if 'cybfmc' in tname or '出院病房名称' in tdesc:
        for sf in source_fields:
            if 'CYBF' in sf['name'] or '出院病房' in sf['desc']:
                return sf['name'], '语义映射', '出院病房->出院病房名称'

    # ===== 医生相关映射规则 =====
    # 主治医师 -> ZZRYSGH
    if 'zzysdm' in tname or '主治医师代码' in tdesc:
        for sf in source_fields:
            if 'ZZRYSGH' in sf['name'] or '主治医师工号' in sf['desc']:
                return sf['name'], '语义映射', '主治医师工号->主治医师代码'
    if 'zzysmc' in tname or '主治医师名称' in tdesc:
        for sf in source_fields:
            if 'ZZYSXM' in sf['name'] or '主治医师姓名' in sf['desc']:
                return sf['name'], '精确映射', '主治医师姓名'

    # 住院医师 -> ZYRYSGH
    if 'zyysdm' in tname or '住院医师代码' in tdesc:
        for sf in source_fields:
            if 'ZYYSGH' in sf['name'] or '住院医师工号' in sf['desc']:
                return sf['name'], '语义映射', '住院医师工号->住院医师代码'
    if 'zyysmc' in tname or '住院医师名称' in tdesc:
        for sf in source_fields:
            if 'ZYYSXM' in sf['name'] or '住院医师姓名' in sf['desc']:
                return sf['name'], '精确映射', '住院医师姓名'

    # 进修医师 -> JXYSGH
    if 'jxysdm' in tname or '进修医生代码' in tdesc:
        for sf in source_fields:
            if 'JXYSGH' in sf['name'] or '进修医师工号' in sf['desc']:
                return sf['name'], '语义映射', '进修医师工号->进修医生代码'
    if 'jxysmc' in tname or '进修医生名称' in tdesc:
        for sf in source_fields:
            if 'JXYSXM' in sf['name'] or '进修医师姓名' in sf['desc']:
                return sf['name'], '精确映射', '进修医师姓名'

    # 实习医师 -> SXYSGH
    if 'sxysdm' in tname or '实习医生代码' in tdesc:
        for sf in source_fields:
            if 'SXYSGH' in sf['name'] or '实习医师工号' in sf['desc']:
                return sf['name'], '语义映射', '实习医师工号->实习医生代码'
    if 'sxysmc' in tname or '实习医生名称' in tdesc:
        for sf in source_fields:
            if 'SXYSXM' in sf['name'] or '实习医师姓名' in sf['desc']:
                return sf['name'], '精确映射', '实习医师姓名'

    # 质控医师 -> ZKYSGH
    if 'zkysdm' in tname or '质控医师代码' in tdesc:
        for sf in source_fields:
            if 'ZKYSGH' in sf['name'] or '质控医师工号' in sf['desc']:
                return sf['name'], '语义映射', '质控医师工号->质控医师代码'
    if 'zkysmc' in tname or '质控医师名称' in tdesc:
        for sf in source_fields:
            if 'ZKYSXM' in sf['name'] or '质控医师姓名' in sf['desc']:
                return sf['name'], '精确映射', '质控医师姓名'

    # 主诊医师 -> ZHZYSGH
    if 'zhzysdm' in tname or '主诊医师代码' in tdesc:
        for sf in source_fields:
            if 'ZHZYSGH' in sf['name'] or '主诊医师工号' in sf['desc']:
                return sf['name'], '语义映射', '主诊医师工号->主诊医师代码'

    # ===== 标志相关映射规则 =====
    # 药物过敏标志 -> YWGMBZ
    if 'ywgmbz' in tname or '药物过敏标志' in tdesc:
        for sf in source_fields:
            if 'YWGMBZ' in sf['name'] or '药物过敏标志' in sf['desc']:
                return sf['name'], '精确映射', '药物过敏标志'

    # 呼吸机使用时长 -> HXJSYSJ
    if 'hxjsysj' in tname or '呼吸机使用时长' in tdesc:
        for sf in source_fields:
            if 'HXJSYSJ' in sf['name'] or '呼吸机使用时长' in sf['desc']:
                return sf['name'], '精确映射', '呼吸机使用时长'

    # 临床路径变异标志 -> LJBYBZ
    if 'ljbybz' in tname or '临床路径变异标志' in tdesc:
        for sf in source_fields:
            if 'LJBYBZ' in sf['name'] or '临床路径变异标志' in sf['desc']:
                return sf['name'], '精确映射', '临床路径变异标志'

    # 使用中医诊疗技术标志 -> ISZYZLJS
    if 'syzyzlsb' in tname or '使用中医诊疗技术' in tdesc:
        for sf in source_fields:
            if 'ISZYZLJS' in sf['name'] or '使用中医诊疗技术标志' in sf['desc']:
                return sf['name'], '语义映射', '使用中医诊疗技术标志'
    if 'syzyzj' in tname or '使用中医诊疗设备' in tdesc:
        for sf in source_fields:
            if 'ISZYZLSB' in sf['name'] or '使用中医诊疗设备标志' in sf['desc']:
                return sf['name'], '语义映射', '使用中医诊疗设备标志'

    # 传染病报告标志 -> CRBBG
    if 'crbbg' in tname or '传染病报告标志' in tdesc:
        for sf in source_fields:
            if 'CRBBG' in sf['name'] or '传染病报告标志' in sf['desc']:
                return sf['name'], '精确映射', '传染病报告标志'

    # 院内跌倒坠床标志 -> YNDDZC
    if 'fsddzcbz' in tname or '跌倒坠床标志' in tdesc:
        for sf in source_fields:
            if 'YNDDZC' in sf['name'] or '院内跌倒' in sf['desc']:
                return sf['name'], '语义映射', '院内跌倒/坠床标志'

    # 呼吸机使用时长 -> HXJSYSJ
    if 'hxjsysj' in tname or '呼吸机使用时长' in tdesc:
        for sf in source_fields:
            if 'HXJSYSJ' in sf['name'] or '呼吸机使用时长' in sf['desc']:
                return sf['name'], '精确映射', '呼吸机使用时长'

    # ===== 手术表专用映射规则 =====
    # 主刀医生
    if 'zdys' in tname or '主刀医生' in tdesc:
        for sf in source_fields:
            if 'SSZXM' in sf['name'] or '手术者姓名' in sf['desc']:
                return sf['name'], '语义映射', '手术者姓名->主刀医生'

    # 第一助手
    if 'dyzs' in tname or '第一助手' in tdesc:
        for sf in source_fields:
            if 'SSYZXM' in sf['name'] or '手术医生I助' in sf['desc']:
                return sf['name'], '语义映射', '手术医生I助->第一助手'

    # 第二助手
    if 'dezs' in tname or '第二助手' in tdesc:
        for sf in source_fields:
            if 'SSEZXM' in sf['name'] or '手术医生II助' in sf['desc']:
                return sf['name'], '语义映射', '手术医生II助->第二助手'

    # 麻醉方式
    if 'mzfs' in tname or '麻醉方式' in tdesc:
        for sf in source_fields:
            if 'MZFFDM' in sf['name'] or 'MZFFMC' in sf['name'] or '麻醉方法' in sf['desc']:
                return sf['name'], '语义映射', '麻醉方法->麻醉方式'

    # 麻醉医师
    if 'mjys' in tname or '麻醉医师' in tdesc or 'mzys' in tname:
        for sf in source_fields:
            if 'MJYSXM' in sf['name'] or '麻醉医师姓名' in sf['desc']:
                return sf['name'], '语义映射', '麻醉医师姓名->麻醉医师'

    # 手术开始时间
    if 'sskssj' in tname or '手术开始时间' in tdesc:
        for sf in source_fields:
            if 'MZKSSJ' in sf['name'] or '麻醉开始' in sf['desc']:
                return sf['name'], '语义映射', '麻醉开始时间->手术开始时间'

    # 手术结束时间
    if 'ssjssj' in tname or '手术结束时间' in tdesc:
        for sf in source_fields:
            if 'MZJSSJ' in sf['name'] or '麻醉结束' in sf['desc']:
                return sf['name'], '语义映射', '麻醉结束时间->手术结束时间'

    # 手术顺序号
    if 'sssxh' in tname or '手术顺序号' in tdesc:
        for sf in source_fields:
            if 'SSJLBH' in sf['name'] or '手术记录流水号' in sf['desc']:
                return sf['name'], '语义映射', '手术记录流水号->手术顺序号'

    # 手术切口愈合等级
    if 'qkyhdj' in tname or '切口愈合等级' in tdesc or 'yhdj' in tname:
        for sf in source_fields:
            if 'SSQKYHDJDM' in sf['name'] or 'SSQKYHDJMC' in sf['name'] or '切口愈合等级' in sf['desc']:
                return sf['name'], '语义映射', '切口愈合等级'

    # 手术级别
    if 'ssdj' in tname or 'ssjbd' in tname or '手术级别' in tdesc or '手术等级' in tdesc:
        for sf in source_fields:
            if 'SSJBD' in sf['name'] or '手术级别' in sf['desc']:
                return sf['name'], '语义映射', '手术级别代码->手术等级代码'

    # ASA分级
    if 'asa' in tname or 'ASA' in tdesc:
        for sf in source_fields:
            if 'MGMZYSFJDM' in sf['name'] or 'ASA' in sf['desc']:
                return sf['name'], '语义映射', 'ASA分级标准代码'

    # zgqkdm -> CYZLJGDM (从主表获取)
    if 'zgqk' in tname or '转归情况' in tdesc:
        for sf in source_fields:
            if 'CYZLJGDM' in sf['name'] or '出院治疗结果' in sf['desc']:
                return sf['name'], '关联映射', '出院治疗结果->转归情况(需关联主表)'

    return None, '无法映射', '源表无' + tdesc + '对应字段'

# ===== 主程序 =====
if __name__ == '__main__':
    import argparse

    parser = argparse.ArgumentParser(description='SQL映射生成器-通用版，自动遍历所有字段不漏字段')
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
        print('  {}: {}字段, 表格{}'.format(ttype, len(data['fields']), data['indices']))
    print('目标表:')
    for ttype, data in target_tables.items():
        print('  {}: {}字段, 表格{}'.format(ttype, len(data['fields']), data['indices']))

    # ===== 生成映射SQL =====
    output_lines = []
    output_lines.append('-- ============================================================')
    output_lines.append('-- SQL映射生成器 - 改进版')
    output_lines.append('-- 自动遍历所有字段，不漏字段')
    output_lines.append('-- ============================================================')

    stats_summary = []

    for ttype in ['诊断表', '手术表', '主表']:
        if ttype not in target_tables:
            continue

        target_fields = target_tables[ttype]['fields']
        source_fields = source_tables.get(ttype, {}).get('fields', [])

        # 诊断表需要关联主表字段
        if ttype == '诊断表':
            source_fields.extend(source_tables.get('主表', {}).get('fields', []))

        # 手术表需要关联主表字段（获取机构名称等）
        if ttype == '手术表':
            source_fields.extend(source_tables.get('主表', {}).get('fields', []))

        # ===== 先预估映射率 =====
        estimated_mapped = 0
        for tf in target_fields:
            source_name, match_type, comment = match_field(tf, source_fields)
            if source_name:
                estimated_mapped += 1
        estimated_rate = estimated_mapped / len(target_fields) * 100

        mapped_count = 0
        sql_lines = []
        sql_lines.append('')
        # ===== skill.md规定的表头格式 =====
        # -- 目标表名 (源表名 → 目标表名) | 字段: N | 已映射: M | 映射率: X%
        source_name_map = {'诊断表': 'TB_CIS_EMR_DIAGNOSIS', '手术表': 'TB_CIS_EMR_OPERAT', '主表': 'TB_CIS_Main'}
        target_name_map = {'诊断表': 'DOM_15BLWS_ZD', '手术表': 'DOM_15BLWS_SS', '主表': 'DOM_15BLWS'}
        sql_lines.append('-- ============================================================')
        sql_lines.append('-- {} ({}) | 字段: {} | 已映射: {} | 映射率: {:.1f}%'.format(
            target_name_map[ttype], source_name_map[ttype] + ' → ' + target_name_map[ttype],
            len(target_fields), estimated_mapped, estimated_rate))
        sql_lines.append('-- ============================================================')
        sql_lines.append('SELECT')

        for tf in target_fields:
            source_name, match_type, comment = match_field(tf, source_fields)

            if source_name:
                mapped_count += 1
                # zdlbmc优先处理（名称）
                if 'zdlbmc' in tf['name'].lower() and match_type == '推导映射':
                    sql_lines.append("    CASE WHEN a.ZDLXQF='1' THEN '中医病名' WHEN a.ZDLXQF='2' THEN '中医证候' WHEN a.ZDLXQF='3' THEN '西医' ELSE NULL END AS {}, ---推导映射:诊断类别名称(1=中医病名,2=中医证候,3=西医)".format(tf['name']))
                # zdlb处理（代码）
                elif 'zdlb' in tf['name'].lower() and 'mc' not in tf['name'].lower() and match_type == '推导映射':
                    sql_lines.append("    CASE WHEN a.{}='1' THEN '1' WHEN a.{}='2' THEN '2' WHEN a.{}='3' THEN '3' ELSE NULL END AS {}, ---推导映射:诊断类型区分->诊断类别代码(1=中医病名,2=中医证候,3=西医)".format(source_name, source_name, source_name, tf['name']))
                elif match_type == '计算映射' and 'ROW_NUMBER' in source_name:
                    sql_lines.append("    ROW_NUMBER() OVER(PARTITION BY a.ZYJZLSH ORDER BY a.ZYZDBZ DESC, a.SSJLBH) AS {}, ---计算映射:诊断序号(按主要诊断优先排序)".format(tf['name']))
                elif match_type == '关联映射':
                    sql_lines.append("    b.{} AS {}, ---{}:{},".format(source_name, tf['name'], match_type, comment))
                else:
                    sql_lines.append("    a.{} AS {}, ---{}:{},".format(source_name, tf['name'], match_type, comment))
            else:
                sql_lines.append("    NULL AS {}, ---{}:{},".format(tf['name'], match_type, comment))

        # 移除最后一个字段的逗号（注释在字段后面，逗号在注释前）
        for i in range(len(sql_lines)-1, -1, -1):
            line = sql_lines[i]
            # 找到包含AS的字段行，移除逗号（逗号在---注释前）
            if ' AS ' in line and line.endswith(','):
                # 移除逗号：将 ", ---" 改为 " ---"
                sql_lines[i] = line.replace(', ---', ' ---')
                break
            elif ' AS ' in line and ', ---' in line:
                sql_lines[i] = line.replace(', ---', ' ---')
                break

        if ttype == '诊断表':
            sql_lines.append("FROM TB_CIS_EMR_DIAGNOSIS a")
            sql_lines.append("LEFT JOIN TB_CIS_Main b ON a.BAH = b.BAH AND a.ZYJZLSH = b.JZLSH;")
        elif ttype == '手术表':
            sql_lines.append("FROM TB_CIS_EMR_OPERAT a;")
        else:
            sql_lines.append("FROM TB_CIS_Main a;")

        mapping_rate = mapped_count / len(target_fields) * 100

        # ===== skill.md规定：映射率<20%时输出源表缺失预警 =====
        if mapping_rate < 20:
            sql_lines.append('')
            sql_lines.append('-- ⚠️ 源表缺失预警: {}'.format(target_name_map[ttype]))
            sql_lines.append('-- 映射率: {:.1f}% (低于20%阈值)'.format(mapping_rate))
            sql_lines.append('-- 原因: 源表无对应表，{}个字段无法映射'.format(len(target_fields) - mapped_count))
            sql_lines.append('-- 建议: 联系源系统补充对应表')

        sql_lines.append('-- 映射统计: 已映射{}字段, 映射率{:.1f}%'.format(mapped_count, mapping_rate))

        output_lines.extend(sql_lines)
        stats_summary.append((ttype, len(target_fields), mapped_count, mapping_rate))

    # 添加汇总统计
    output_lines.append('')
    output_lines.append('-- ============================================================')
    output_lines.append('-- 映射统计汇总')
    output_lines.append('-- ============================================================')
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