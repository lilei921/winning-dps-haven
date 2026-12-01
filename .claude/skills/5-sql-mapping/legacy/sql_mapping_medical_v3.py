#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""
SQL映射生成器 - 医疗领域通用版 v3.0
合并优化版：整合各脚本优点 + 扩展医疗系统表名识别

功能特性：
1. 支持多种医疗系统表名识别（深圳标准、卫宁CDR、HIS、LIS、EMR、BKHIP等）
2. 完整的医疗词汇拼音对照表
3. 核心含义校验防止错误映射
4. 自动遍历所有字段不漏字段
5. 支持多种文档表格结构

使用方法：
    python sql_mapping_medical_v3.py --source 源表.docx --target 目标表.docx --output 结果.sql
"""

import docx
import sys
import io
import re
import argparse

sys.stdout = io.TextIOWrapper(sys.stdout.buffer, encoding='utf-8')

# ============================================================
# 一、医疗系统表名识别规则（扩展版）
# ============================================================

TABLE_TYPE_PATTERNS = {
    # 源表识别规则（按优先级排序）
    'source': {
        '诊断表': [
            'TB_CIS_EMR_DIAGNOSIS', 'TB_CIS_DIAG', 'DC_MEDICAL_RECORD_HOME_DIAG',
            'HIS_DIAGNOSIS', 'HIS_DIAG', 'HIS_JBZD', 'EMR_DIAGNOSIS', 'EMR_DIAG',
            'DIAGNOSIS', '_DIAG', '_ZD', '诊断记录', '疾病诊断', '诊断信息',
            'BKHIP_DIAG', 'MAHP_DIAG', 'TJ_DIAG'
        ],
        '手术表': [
            'TB_CIS_EMR_OPERAT', 'TB_CIS_OPER', 'TB_CIS_SURG', 'DC_MEDICAL_RECORD_HOME_OPER',
            'HIS_OPERATION', 'HIS_OPER', 'HIS_SURGERY', 'HIS_SS', 'EMR_OPERATION', 'EMR_OPER',
            'OPERATION', '_OPER', '_SURG', '_SS', '手术记录', '手术操作', '手术信息',
            'BKHIP_OPER', 'MAHP_OPER', 'TJ_OPER'
        ],
        'ICU表': [
            'TB_CIS_EMR_ICU', 'TB_CIS_ICU', 'HIS_ICU', 'EMR_ICU',
            '_ICU', '重症监护', 'ICU记录', '监护记录'
        ],
        '检验表': [
            'Masthead', 'Mastresult', 'Mastest', 'MastSurvey',
            'HIS_LIS', 'LIS_REPORT', 'LIS_RESULT', '_LIS',
            '检验报告', '检验结果', '标本', '检验信息',
            'MEDTECH_LIS', 'BKHIP_LIS'
        ],
        '微生物表': [
            'HIS_MIS', 'MIS_REPORT', '_MIS', '微生物', '细菌鉴定', '药敏',
            'MEDTECH_MIS', 'BKHIP_MIS'
        ],
        '中医表': [
            'TB_CIS_ZYK', 'TB_CIS_TCM', 'HIS_TCM', 'EMR_TCM',
            '_ZYK', '_TCM', '_ZY', '中医科', '中医病案', '中医诊断',
            'MAHP_ZYK'
        ],
        '费用表': [
            'TB_CIS_COST', 'TB_CIS_FEE', 'HIS_FEE', 'HIS_COST',
            '_COST', '_FEE', '_FY', '费用', '收费', '结算',
            'BKHIP_COST', 'MAHP_COST'
        ],
        '患者表': [
            'HIS_PATIENT', 'HIS_PAT', 'HIS_HZ', 'PATIENT_INFO',
            '_PATIENT', '_PAT', '_HZ', '患者信息', '病人信息',
            'MAHP_PATIENT'
        ],
        '就诊表': [
            'HIS_VISIT', 'HIS_ADMISSION', 'HIS_JZ', 'VISIT_INFO',
            '_VISIT', '_ADMISSION', '_JZ', '就诊记录', '入院记录',
            'MAHP_VISIT'
        ],
        '主表': [
            'TB_CIS_Main', 'TB_CIS_HOME', 'TB_CIS_0607', 'DC_MEDICAL_RECORD_HOME_0607',
            'HIS_MAIN', 'HIS_HOME', 'EMR_MAIN', 'EMR_HOME',
            '_MAIN', '_HOME', '_0607', '主体表', '住院病案首页', '病案首页',
            'BKHIP_HDR', 'MAHP_MAIN', '首页', '中医科病案首页'
        ],
    },

    # 目标表识别规则
    'target': {
        '诊断表': [
            'DOM_*诊断', 'DOM_*DIAG', 'DOM_*ZD', 'MAHP_*诊断', 'MAHP_*DIAG',
            '住院病案首页诊断', '诊断表', '_诊断表', '_DIAG'
        ],
        '手术表': [
            'DOM_*手术', 'DOM_*OPER', 'DOM_*SS', 'MAHP_*手术', 'MAHP_*OPER',
            '住院病案首页手术', '手术表', '_手术表', '_OPER'
        ],
        'ICU表': [
            'DOM_*ICU', 'MAHP_*ICU', '_ICU表', 'ICU表'
        ],
        '检验表': [
            'DOM_*LIS', 'DOM_*检验', 'MEDTECH_LIS*', '_检验表', '_LIS'
        ],
        '微生物表': [
            'DOM_*MIS', 'DOM_*微生物', 'MEDTECH_MIS*', '_微生物表', '_MIS'
        ],
        '中医表': [
            'DOM_*ZYK', 'DOM_*中医', 'MAHP_*ZYK', '_中医表', '_ZYK'
        ],
        '费用表': [
            'DOM_*费用', 'DOM_*FEE', 'DOM_*COST', '_费用表', '_COST', '_FEE'
        ],
        '患者表': [
            'DOM_*患者', 'DOM_*PATIENT', 'MAHP_*PATIENT', '_患者表'
        ],
        '就诊表': [
            'DOM_*就诊', 'DOM_*VISIT', 'DOM_*入院', '_就诊表', '_VISIT'
        ],
        '主表': [
            'DOM_15BLWS', 'DOM_*首页', 'DOM_*MAIN', 'MAHP_*首页',
            '住院病案首页', '病案首页', '首页表', 'MAIN表'
        ],
    }
}

# ============================================================
# 二、医疗词汇拼音对照表（完整版）
# ============================================================

PINYIN_MEDICAL_MAP = {
    # ===== 患者基本信息 =====
    'xm': '姓名', 'hzxm': '患者姓名', 'xm': '姓名',
    'xb': '性别', 'xbdm': '性别代码', 'xbmc': '性别名称',
    'nl': '年龄', 'nls': '年龄岁', 'nly': '年龄月', 'brnl': '病人年龄',
    'csrq': '出生日期', 'csny': '出生日期', 'csny': '出生年月',
    'sfz': '身份证', 'zjhm': '证件号', 'idcard': '身份证',
    'bah': '病案号', 'mahp': '病案号', 'zyh': '住院号',
    'jzlsh': '就诊流水号', 'zyjzlsh': '住院就诊流水号',
    'patid': '患者ID', 'personid': '人员ID', 'hospnum': '住院号',

    # ===== 联系方式 =====
    'dh': '电话', 'lxdh': '联系电话', 'lxrdh': '联系人电话',
    'xzzdh': '现住址电话', 'hkd': '户口电话', 'gzdwdh': '单位电话',

    # ===== 地址信息 =====
    'dz': '地址', 'jzd': '居住地址', 'jzdz': '居住地址', 'jz': '居住地',
    'hkdz': '户口地址', 'hk': '户口',
    'jg': '籍贯', 'csd': '出生地', 'csdz': '出生地址',
    'gzdw': '工作单位', 'gzdwdz': '单位地址', 'gzdwyb': '单位邮编',
    'she': '省', 'shi': '市', 'xia': '县', 'xng': '乡', 'vlg': '村',
    'cun': '村', 'mph': '门牌号', 'xz': '乡镇', 'sq': '市',

    # ===== 民族国籍婚姻职业 =====
    'gj': '国籍', 'gjdm': '国籍代码', 'gjmc': '国籍名称',
    'mz': '民族', 'mzdm': '民族代码', 'mzmc': '民族名称',
    'hyzk': '婚姻状况', 'hyzkdm': '婚姻状况代码', 'hyzkmc': '婚姻状况名称',
    'zy': '职业', 'zybm': '职业类别代码', 'zymc': '职业名称',

    # ===== 入院出院 =====
    'ry': '入院', 'rysj': '入院时间', 'rysj': '入院日期时间',
    'cy': '出院', 'cysj': '出院时间', 'cysj': '出院日期时间',
    'ryks': '入院科室', 'ryksbm': '入院科室编码', 'ryksmc': '入院科室名称',
    'cyks': '出院科室', 'cyksbm': '出院科室编码', 'cyksmc': '出院科室名称',
    'rybq': '入院病区', 'rybf': '入院病房',
    'cybq': '出院病区', 'cybf': '出院病房',
    'ch': '床号', 'rych': '入院床号', 'cych': '出院床号',
    'rytj': '入院途径', 'rylxdm': '入院类型代码', 'rylxmc': '入院类型名称',
    'ryqk': '入院时情况', 'ryqkdm': '入院时情况代码',
    'zycs': '住院次数', 'zyts': '住院天数', 'sjzyts': '实际住院天数',
    'lyfs': '离院方式', 'lyfsdm': '离院方式代码', 'lyfsmc': '离院方式名称',
    'cyfs': '出院方式', 'cyfsdm': '出院方式代码',

    # ===== 医疗机构 =====
    'yljg': '医疗机构', 'yljgdm': '医疗机构代码', 'yljgmc': '医疗机构名称',
    'hospital': '医院', 'dept': '科室', 'ks': '科室',
    'location': '科室', 'locationid': '科室ID', 'locationname': '科室名称',

    # ===== 卡号信息 =====
    'kh': '卡号', 'cardno': '卡号', 'klx': '卡类型',
    'jkkh': '健康卡号', 'jkkh': '健康卡号',

    # ===== 联系人 =====
    'lxr': '联系人', 'lxrxm': '联系人姓名', 'lxrdz': '联系人地址',
    'lxrgx': '联系人关系', 'lxgx': '联系关系',

    # ===== 诊断相关 =====
    'zd': '诊断', 'jb': '疾病',
    'jbzd': '疾病诊断', 'jbzddm': '疾病诊断代码', 'jbzdmc': '疾病诊断名称',
    'zddm': '诊断代码', 'zdmc': '诊断名称',
    'zdlx': '诊断类型', 'zdlxdm': '诊断类型代码', 'zdlxqf': '诊断类型区分',
    'zdlb': '诊断类别', 'zdlbdm': '诊断类别代码', 'zdlbmc': '诊断类别名称',
    'zyzd': '主要诊断', 'zyzdbz': '是否主要诊断',
    'rybq': '入院病情', 'rybqqk': '入院疾病病情',
    'rybqqkdm': '入院疾病病情代码', 'rybqqkmc': '入院疾病病情名称',
    'zdyj': '诊断依据', 'zdyjdm': '诊断依据代码', 'zdyjsm': '诊断依据说明',
    'zgqk': '转归情况', 'zgqkdm': '转归情况代码', 'zgqkmc': '转归情况名称',
    'fhcd': '分化程度', 'fhcddm': '分化程度代码',
    'zdxh': '诊断序号', 'zdjllsh': '诊断流水号',

    # ===== 手术相关 =====
    'ss': '手术', 'cz': '操作', 'sscz': '手术操作',
    'ssczdm': '手术操作代码', 'ssczmc': '手术操作名称', 'ssmc': '手术名称',
    'ssjlbh': '手术记录流水号', 'sssxh': '手术顺序号',
    'ssczrq': '手术操作日期', 'sskssj': '手术开始时间', 'ssjssj': '手术结束时间',
    'sscxsj': '手术持续时间', 'ssjbd': '手术级别代码',
    'zcbz': '主要手术标志', 'zcbz': '主次标志',
    'sszx': '手术者', 'sszxm': '手术者姓名', 'zdys': '主刀医生',
    'ssyz': '手术医生I助', 'ssyzxm': '手术医生I助姓名', 'dys': '第一助手',
    'ssez': '手术医生II助', 'ssezxm': '手术医生II助姓名', 'des': '第二助手',
    'ssqkyhdj': '切口愈合等级', 'ssqkyhdjdm': '切口愈合等级代码',
    'qkyhdj': '切口愈合等级', 'qkdj': '切口等级', 'yhdj': '愈合等级',
    'sshzlx': '手术患者类型', 'sshzlxdm': '手术患者类型代码',

    # ===== 麻醉相关 =====
    'mz': '麻醉', 'mzff': '麻醉方法', 'mzffdm': '麻醉方法代码',
    'mzfs': '麻醉方式', 'mzfsdm': '麻醉方式代码',
    'mzys': '麻醉医生', 'mjys': '麻醉医师', 'mjysxm': '麻醉医师姓名',
    'mzkssj': '麻醉开始时间', 'mzjssj': '麻醉结束时间',
    'mzhbz': '麻醉合并症', 'mzhbzdm': '麻醉合并症代码',
    'mzfy': '麻醉反应', 'mzfydm': '麻醉反应代码',
    'mzyw': '麻醉药物', 'mzywmc': '麻醉药物名称', 'mzywbm': '麻醉药物编码',
    'mgmzysfj': 'ASA分级', 'mgmzysfjdm': 'ASA分级代码',

    # ===== ICU相关 =====
    'icu': '重症监护', 'iculsh': 'ICU流水号',
    'icujrrq': '监护室进入时间', 'icutcrq': '监护室退出时间',
    'icudm': '重症监护室代码', 'icuyy': '重症监护原因',
    'hldj': '护理等级', 'hldjdm': '护理等级代码', 'hlts': '护理天数',

    # ===== 检验相关 =====
    'lab': '检验', 'lis': '检验', 'masthead': '标本基本信息',
    'mastresult': '标本结果', 'mastest': '检验项目', 'mastsurvey': '患者信息',
    'labnum': '标本号', 'labnum': '检验条码',
    'testnum': '检验项目编码', 'testdesc': '检验项目名称',
    'result': '检验结果', 'units': '结果单位',
    'refvalue': '参考范围', 'lowvalue': '低限', 'highvalue': '高限',
    'refflag': '异常标识', 'panflag': '危急标识',
    'datecol': '采样时间', 'recvdate': '接收时间', 'rptdate': '报告时间',
    'resstatus': '报告状态', 'billflag': '计费标志',

    # ===== 病理相关 =====
    'bl': '病理', 'blh': '病理号', 'blzd': '病理诊断',
    'blzddm': '病理诊断代码', 'blzdmc': '病理诊断名称',

    # ===== 医护人员 =====
    'ys': '医生', 'ysgh': '医生工号', 'ysxm': '医生姓名',
    'zrys': '主任医师', 'zrysgh': '主任医师工号', 'zrysxm': '主任医师姓名',
    'fzrys': '副主任医师', 'fzrysgh': '副主任医师工号', 'fzrysxm': '副主任医师姓名',
    'zzys': '主治医师', 'zzysgh': '主治医师工号', 'zzysxm': '主治医师姓名',
    'zyys': '住院医师', 'zyysgh': '住院医师工号', 'zyysxm': '住院医师姓名',
    'zhzys': '主诊医师', 'zhzysgh': '主诊医师工号',
    'jxys': '进修医师', 'jxysgh': '进修医师工号', 'jxysxm': '进修医师姓名',
    'sxys': '实习医师', 'sxysh': '实习医师工号', 'sxysxm': '实习医师姓名',
    'bmy': '编码员', 'bmygh': '编码员工号', 'bmyxm': '编码员姓名',
    'zkys': '质控医师', 'zkysh': '质控医师工号', 'zkysxm': '质控医师姓名',
    'zkhs': '质控护士', 'zkhsh': '质控护士工号', 'zkhsmc': '质控护士姓名',
    'zrhs': '责任护士', 'zrhsh': '责任护士工号', 'zrhsmc': '责任护士姓名',
    'hsz': '护士长', 'hszgh': '护士长工号', 'hszxm': '护士长姓名',
    'hs': '护士', 'hsgm': '护士工号',

    # ===== 费用相关 =====
    'f': '费', 'fee': '费用', 'cost': '费用',
    'zfy': '总费用', 'zyzfy': '住院总费用', 'zfje': '自付金额',
    'zyf': '住院费', 'zlf': '诊疗费', 'zhf': '治疗费',
    'hlf': '护理费', 'ssf': '手术费', 'mzf': '麻醉费',
    'kff': '康复费', 'jcf': '检查费', 'hyf': '化验费',
    'sxf': '输血费', 'syf': '输氧费', 'tsf': '透视费', 'spf': '摄片费',
    'xyf': '西药费', 'kjywf': '抗菌药物费', 'kjywf': '抗菌药物费用',
    'zcyf': '中成药费', 'zcaf': '中草药费',
    'qtf': '其他费用', 'ylfwf': '医疗服务费',
    'zlczf': '治疗操作费', 'blzdf': '病理诊断费',
    'syszdf': '实验室诊断费', 'yxxzdf': '影像学诊断费',
    'lczdxmf': '临床诊断项目费', 'fsszlxmf': '非手术治疗项目费',
    'lcwlzlf': '临床物理治疗费', 'sszlf': '手术治疗费',
    'zyzlf': '中医治疗费', 'zyzdf': '中医诊断费',
    'zywzf': '中医外治费', 'zygsf': '中医骨伤费',
    'zcyjff': '针刺灸法费', 'zytnzlf': '中医推拿费',
    'zygczlf': '中医肛肠费', 'zytszlf': '中医特殊治疗费',
    'zyqtf': '中医其他费', 'zytstpf': '中药特殊调配费',
    'bzssf': '辨证施膳费', 'zyzjf': '中药制剂费',
    'xf': '血费', 'bdbzpf': '白蛋白制品费',
    'qdbzpf': '球蛋白制品费', 'nxyzzpf': '凝血因子制品费',
    'xbyzzpf': '细胞因子制品费', 'cyczlf': '检查材料费',
    'zlyclf': '治疗材料费', 'ssyclf': '手术材料费',
    'ssclf': '手术材料费', 'jcyclf': '检查一次性材料费',

    # ===== 新生儿相关 =====
    'xse': '新生儿', 'xsecstz': '新生儿出生体重', 'xserytz': '新生儿入院体重',
    'xsejbsc': '新生儿疾病筛查', 'xsexb': '新生儿性别',

    # ===== 血型相关 =====
    'xx': '血型', 'xxdm': '血型代码', 'aboxx': 'ABO血型',
    'rhxx': 'RH血型', 'rhxxdm': 'RH血型代码',
    'hxbsxl': '红细胞输血量', 'xxbsxl': '血小板输血量',
    'xjsxl': '血浆输血量', 'qxsxl': '全血输血量', 'qtsxl': '其他输血量',

    # ===== 标志相关 =====
    'bz': '标志', 'xgbz': '修改标志', 'swbz': '死亡标识',
    'swhzsjbz': '尸检标志', 'sj': '是否尸检',
    'crbbg': '传染病报告', 'zlbg': '肿瘤报告',
    'ywgmbz': '药物过敏标志', 'ywgm': '药物过敏',
    'sfcxwjn': '危重急症疑难', 'wzbz': '危重标志', 'ynbz': '疑难标志', 'jzbz': '急症标志',
    'sslclj': '临床路径', 'ljbybz': '临床路径变异',
    'sxfy': '输血反应', 'syfy': '输液反应',
    'ynddzc': '跌倒坠床', 'sffsy': '压疮标志',
    'qjcs': '抢救次数', 'cgcs': '成功次数',
    'zzyjh': '再住院计划', 'zzyjh_31': '31天再住院',
    'isbzsh': '辨证施护', 'isjgyzyj': '中药制剂标志',
    'iszyzlsb': '中医设备标志', 'iszyzljs': '中医技术标志',

    # ===== 诊断符合 =====
    'mzcyzd': '门诊出院诊断符合', 'rycyzd': '入院出院诊断符合',
    'sqshzd': '术前术后诊断符合', 'lcblzd': '临床病理诊断符合',
    'fsblzd': '放射病理诊断符合', 'fsshzd': '放射术后诊断符合',
    'cyblzd': '出院病理诊断符合', 'lzsjzd': '临床尸检诊断符合',

    # ===== 时间相关 =====
    'sj': '时间', 'rq': '日期', 'sjscsj': '数据上传时间',
    'jlscsj': '接收时间', 'ywscsj': '数据生成时间',
    'gxrq': '更新时间', 'zkrq': '质控日期',
    'qzrq': '确诊日期', 'hxjsysj': '呼吸机使用时长',

    # ===== 系统字段 =====
    'jlzt': '记录状态', 'mj': '密级', 'bz': '备注',
    'bzlmc': '病案质量名称', 'bazldm': '病案质量代码',
    'brly': '病人来源', 'zllb': '治疗类别',
    'ylfffs': '医疗付费方式', 'ylbxlb': '医疗保险类别',
    'ylbxlbdm': '医疗保险类别代码',

    # ===== 转科相关 =====
    'zkk': '转科科室', 'zkkbm': '转科科室编码',
    'szbq': '所转病区', 'zk': '转科',

    # ===== 颅脑损伤昏迷 =====
    'ryqhmsjt': '入院前昏迷时间天', 'ryhhmsjt': '入院后昏迷时间天',
    'ryqhmsjs': '入院前昏迷时间小时', 'ryhhmsjs': '入院后昏迷时间小时',
    'ryqhmsjf': '入院前昏迷时间分钟', 'ryhhmsjf': '入院后昏迷时间分钟',

    # ===== 检验域专用 =====
    'medtech': '医技', 'medtech_rpt': '医技报告',
    'medtech_rpt_no': '医技报告单号', 'medtech_rpt_status': '医技报告状态',
    'labtest': '检验', 'labtest_index': '检验指标',
    'labtest_barcode': '检验条码', 'labtest_result': '检验结果',
    'speci': '标本', 'speci_no': '标本编码', 'speci_name': '标本名称',
    'sampled_at': '采样时间', 'receive_at': '接收时间', 'submitted_at': '送检时间',
    'report_at': '报告时间', 'req_at': '申请时间',
    'req_doctor': '申请医生', 'inspection_operator': '检验医生',
    'check_operator': '核对人员', 'critical_value': '危急值',
    'critical_flag': '危急标志', 'lab_exam_method': '检验方法',

    # ===== 其他 =====
    'yygr': '医院感染', 'yygrmc': '医院感染名称', 'yygrjg': '医院感染结果',
    'sszd': '损伤中毒', 'sszdbm': '损伤中毒编码',
    'cyzljg': '出院治疗结果', 'cyzljgdm': '出院治疗结果代码',
    'hldjmc': '护理等级名称', 'njsyy': '离院后接收机构',
}

# ============================================================
# 三、含义相近的交叉映射（特殊规则）
# ============================================================

MEANING_CROSS_MAP = {
    # 记录状态 ↔ 修改标志
    'jlzt': ['xgbz', 'jlzt', 'sjqybz'],
    'xgbz': ['jlzt', 'xgbz'],

    # 时间字段交叉映射
    'jlscsj': ['sjscsj', 'jlscsj', 'ywscsj', 'gxrq', 'receive_at'],
    'sjscsj': ['jlscsj', 'sjscsj', 'ywscsj', 'upload_at'],
    'ywscsj': ['sjscsj', 'jlscsj', 'ywscsj', 'gxrq', 'created_at'],
    'gxrq': ['ywscsj', 'jlscsj', 'gxrq', 'update_at'],

    # 姓名 ↔ 患者姓名
    'xm': ['xm', 'hzxm', 'name', 'patientnamech'],
    'hzxm': ['xm', 'hzxm', 'patientnamech'],

    # 诊断类别 ↔ 诊断类型区分
    'zdlb': ['zdlxqf', 'zdlxdm', 'zdlb', 'zdlbdm'],
    'zdlbmc': ['zdlxqf', 'zdlbmc'],

    # 麻醉医生 ↔ 麻醉医师
    'mzysxm': ['mjysxm', 'mzysxm', 'mjysxm'],
    'mzysmc': ['mjysxm', 'mzysmc'],

    # 主刀医生 ↔ 手术者
    'zdysxm': ['sszxm', 'zdysxm'],

    # 入院科室 ↔ 入院科室编码
    'ryksdm': ['ryksbm', 'ryksdm', 'ryks_code'],
    'ryksmc': ['ryksmc', 'ryks_name'],

    # 出院科室 ↔ 出院科室编码
    'cyksdm': ['cyksbm', 'cyksdm'],
    'cyksmc': ['cyksmc'],

    # 入院途径 ↔ 入院类型
    'rytjdm': ['rylxdm', 'rytjdm'],
    'rytjmc': ['rylxmc', 'rytjmc'],

    # 住院天数 ↔ 实际住院天数
    'zyts': ['sjzyts', 'zyts', 'zy_ts'],

    # 患者ID ↔ 身份证号
    'patid': ['sfz', 'patid', 'personid', 'idcard_no'],

    # 检验报告 ↔ 标本
    'medtech_rpt_id': ['masthead_id', 'medtech_rpt_id'],
    'medtech_rpt_no': ['lab_num', 'medtech_rpt_no'],
}

# ============================================================
# 四、核心含义关键词（防止错误映射）
# ============================================================

CORE_MEANINGS = [
    # 业务域关键词
    '手术', '诊断', '麻醉', '检验', '微生物', '病理', 'ICU', '中医',
    # 人员关键词
    '医生', '护士', '主任', '主治', '住院医', '责任', '质控', '进修', '实习',
    '主刀', '助手', '编码员',
    # 机构关键词
    '科室', '病区', '病房', '床号', '医疗机构', '医院',
    # 业务关键词
    '入院', '出院', '就诊', '住院', '门诊', '患者', '病人', '病案',
    # 诊断关键词
    '疾病', '主要诊断', '诊断类型', '诊断类别', '入院病情', '转归',
    # 手术关键词
    '切口', '愈合', '等级', '级别', '并发症', '感染', '微创', '标志',
    # 检验关键词
    '标本', '结果', '危急值', '检验项目', '异常',
    # 费用关键词
    '费用', '费', '金额', '总费用', '自付',
    # 时间关键词
    '时间', '日期', '开始', '结束', '采样', '接收', '报告',
    # 地址关键词
    '地址', '省', '市', '县', '乡', '村', '门牌', '籍贯', '出生地',
    # 标志关键词
    '标志', '标识', '状态', '修改', '删除', '死亡', '尸检',
    # 其他
    '血型', '输血', '新生儿', '体重', '婚姻', '民族', '国籍', '职业',
    '联系', '电话', '单位', '卡号', '身份证', '证件',
    # 特殊区分（防止混淆）
    '主要', '主次', '重返', '择期', '清洁', '异物', '迁移',
    '门诊', '术后', '术前', 'ASA', '分级', '协会',
]

# ============================================================
# 五、后缀转换规则
# ============================================================

SUFFIX_MAP = {
    '_dm': '_code', '_bm': '_code', '_cd': '_code',
    '_mc': '_name', '_nm': '_name',
    '_sj': '_at', '_rq': '_date', '_time': '_at',
    '_f': '_fee', '_fy': '_fee',
    '_bz': '_flag',
    '_gh': '_code', '_id': '_id',
    '_no': '_no', '_h': '_no',
    '_xm': '_name',
    'dm': 'code', 'bm': 'code', 'mc': 'name',
}

# ============================================================
# 六、文档解析函数（支持多种表格结构）
# ============================================================

def identify_table_type(text, is_source=True):
    """根据文本识别表格类型"""
    patterns = TABLE_TYPE_PATTERNS['source'] if is_source else TABLE_TYPE_PATTERNS['target']

    for table_type, keywords in patterns.items():
        for keyword in keywords:
            if keyword in text.upper() or keyword in text:
                return table_type

    return '主表'  # 默认归类为主表

def parse_doc_tables(filepath, is_source=False):
    """解析文档，提取所有表格及其归属"""
    doc = docx.Document(filepath)

    current_table_type = None
    table_assignments = {}
    table_idx = 0

    for element in doc.element.body:
        if element.tag.endswith('p'):
            text = element.text.strip() if element.text else ''
            if text:
                current_table_type = identify_table_type(text, is_source)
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

            if len(rows) > 0:
                header = rows[0]
                fields = []

                # ===== 智能识别字段列位置 =====
                field_col = None
                desc_col = None

                if is_source:
                    # 源表：查找"字段名"列
                    for col_idx, h in enumerate(header):
                        h_upper = h.upper().replace(' ', '').replace('\n', '')
                        if '字段名' in h or 'FIELD' in h_upper or '列名' in h:
                            field_col = col_idx
                        if '数据项' in h or '说明' in h or '描述' in h or 'COMMENT' in h_upper:
                            desc_col = col_idx

                    # 默认值（深圳标准）
                    if field_col is None:
                        field_col = 2  # 第3列
                    if desc_col is None:
                        desc_col = 1  # 第2列
                else:
                    # 目标表：字段名通常在第1列
                    field_col = 0
                    desc_col = 1

                # 解析字段
                start_row = 1 if any(kw in ''.join(header).upper() for kw in ['代码', '字段', 'FIELD', '名称', '数据类型']) else 0

                for row_idx in range(start_row, len(rows)):
                    row = rows[row_idx]
                    if len(row) > field_col and row[field_col]:
                        field_name = row[field_col].replace(' ', '').replace('\n', '')
                        field_desc = row[desc_col] if desc_col is not None and len(row) > desc_col else ''

                        # 过滤无效字段
                        if field_name and field_name not in ['', 'YLYL1', 'YLYL2', '预留', '代码', '名称', '数据类型', '填写要求', '注释']:
                            fields.append({'name': field_name, 'desc': field_desc, 'table_idx': idx})

                if ttype not in tables_data:
                    tables_data[ttype] = {'fields': [], 'indices': []}
                tables_data[ttype]['fields'].extend(fields)
                tables_data[ttype]['indices'].append(idx)

    return tables_data

# ============================================================
# 七、核心含义校验函数
# ============================================================

def get_core_meaning(field_desc):
    """从描述中提取核心含义关键词"""
    meanings = []
    for word in CORE_MEANINGS:
        if word in field_desc:
            meanings.append(word)
    return meanings

def validate_meaning_match(target_desc, source_desc):
    """校验目标字段和源字段的核心含义是否匹配"""
    target_meanings = get_core_meaning(target_desc)
    source_meanings = get_core_meaning(source_desc)

    # 如果都没有核心含义，允许匹配
    if not target_meanings and not source_meanings:
        return True

    # 如果有共同的核心含义，允许匹配
    common_meanings = set(target_meanings) & set(source_meanings)
    if common_meanings:
        return True

    # 目标的核心含义必须出现在源描述中
    for tm in target_meanings:
        if tm not in source_desc:
            return False

    return True

# ============================================================
# 八、字段匹配函数（完整版）
# ============================================================

def match_field(target_field, source_fields):
    """匹配目标字段到源表字段"""
    tname = target_field['name'].lower().replace('_', '').replace(' ', '')
    tdesc = target_field['desc']
    tmeanings = get_core_meaning(tdesc)

    # ===== 1. 精确匹配 =====
    for sf in source_fields:
        sname = sf['name'].lower().replace('_', '').replace(' ', '')
        if tname == sname:
            return sf['name'], '精确映射', tdesc

    # ===== 2. 含义相近的交叉匹配 =====
    for target_key, source_keys in MEANING_CROSS_MAP.items():
        if target_key in tname:
            for sf in source_fields:
                sname = sf['name'].lower().replace('_', '').replace(' ', '')
                for source_key in source_keys:
                    if source_key in sname:
                        return sf['name'], '语义映射', sf['desc'] + '->' + tdesc

    # ===== 3. 拼音对照匹配 =====
    for py, cn in PINYIN_MEDICAL_MAP.items():
        if py in tname or cn in tdesc:
            for sf in source_fields:
                sname = sf['name'].lower().replace('_', '').replace(' ', '')
                sdesc = sf['desc']

                # 源字段包含拼音缩写
                if py in sname or py == sname:
                    # 校验含义匹配
                    if cn in sdesc or validate_meaning_match(tdesc, sdesc):
                        return sf['name'], '语义映射', sdesc + '->' + tdesc

    # ===== 4. 后缀转换匹配 =====
    for suffix_src, suffix_tgt in SUFFIX_MAP.items():
        if suffix_src in target_field['name'].lower():
            target_base = target_field['name'].lower().replace(suffix_src, suffix_tgt).replace('_', '')
            for sf in source_fields:
                sname = sf['name'].lower().replace('_', '').replace(' ', '')
                if target_base == sname:
                    if validate_meaning_match(tdesc, sf['desc']):
                        return sf['name'], '语义映射', sf['desc'] + '->' + tdesc

    # ===== 5. 描述完全匹配 =====
    for sf in source_fields:
        sdesc = sf['desc']
        if sdesc and tdesc and sdesc == tdesc:
            return sf['name'], '语义映射', sdesc

    # ===== 6. 描述关键词匹配 =====
    if tmeanings:
        for sf in source_fields:
            sdesc = sf['desc']
            smeanings = get_core_meaning(sdesc)

            # 检查是否有共同关键词
            common = set(tmeanings) & set(smeanings)
            if common:
                # 更严格：所有目标关键词在源描述中
                all_in_source = all(tm in sdesc for tm in tmeanings)
                if all_in_source:
                    return sf['name'], '语义映射', sdesc + '->' + tdesc

    # ===== 7. 特殊推导映射 =====
    # zdxh -> ROW_NUMBER
    if 'zdxh' in tname or '诊断序号' in tdesc:
        return 'ROW_NUMBER()', '计算映射', 'ROW_NUMBER() OVER(PARTITION BY 排序)'

    # sssxh -> ROW_NUMBER
    if 'sssxh' in tname or '手术顺序号' in tdesc:
        return 'ROW_NUMBER()', '计算映射', 'ROW_NUMBER() OVER(PARTITION BY 排序)'

    # ===== 8. 无法映射 =====
    return None, '无法映射', '源表无' + tdesc + '对应字段'

# ============================================================
# 九、SQL生成函数
# ============================================================

def generate_sql(target_table_name, source_table_name, target_fields, source_fields, table_type):
    """生成映射SQL"""

    # 先遍历所有字段，计算映射结果
    field_results = []
    mapped_count = 0

    for tf in target_fields:
        source_name, match_type, comment = match_field(tf, source_fields)
        field_results.append((tf, source_name, match_type, comment))
        if source_name:
            mapped_count += 1

    total_count = len(target_fields)
    mapping_rate = mapped_count / total_count * 100 if total_count > 0 else 0

    # 生成SQL
    sql_lines = []
    sql_lines.append('-- ============================================================')
    sql_lines.append('-- {} ({}) | 字段: {} | 已映射: {} | 映射率: {:.1f}%'.format(
        target_table_name, source_table_name + ' → ' + target_table_name,
        total_count, mapped_count, mapping_rate))
    sql_lines.append('-- ============================================================')
    sql_lines.append('SELECT')

    for tf, source_name, match_type, comment in field_results:
        if source_name:
            if match_type == '计算映射' and 'ROW_NUMBER' in str(source_name):
                sql_lines.append("    {} AS {}, ---{}:{}".format(source_name, tf['name'], match_type, comment))
            else:
                sql_lines.append("    a.{} AS {}, ---{}:{},".format(source_name, tf['name'], match_type, comment))
        else:
            sql_lines.append("    NULL AS {}, ---{}:{},".format(tf['name'], match_type, comment))

    # 移除最后一个逗号
    for i in range(len(sql_lines)-1, -1, -1):
        if ' AS ' in sql_lines[i] and sql_lines[i].endswith(','):
            sql_lines[i] = sql_lines[i][:-1]
            break

    # FROM语句
    sql_lines.append("FROM {} a;".format(source_table_name))

    # 映射率预警
    if mapping_rate < 20:
        sql_lines.append('')
        sql_lines.append('-- ⚠️ 源表缺失预警: {}'.format(target_table_name))
        sql_lines.append('-- 映射率: {:.1f}% (低于20%阈值)'.format(mapping_rate))
        sql_lines.append('-- 建议: 检查源表是否完整或联系源系统补充数据')

    sql_lines.append('')

    return sql_lines, total_count, mapped_count, mapping_rate

# ============================================================
# 十、主程序
# ============================================================

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description='SQL映射生成器-医疗领域通用版v3.0')
    parser.add_argument('--source', required=True, help='源表文档路径(.docx)')
    parser.add_argument('--target', required=True, help='目标表文档路径(.docx)')
    parser.add_argument('--output', default='mapping_result.sql', help='输出SQL文件路径')
    parser.add_argument('--db-type', default='PostgreSQL', choices=['PostgreSQL', 'Oracle', 'MySQL'], help='数据库类型')
    args = parser.parse_args()

    source_path = args.source
    target_path = args.target
    output_path = args.output
    db_type = args.db_type

    # 解析文档
    source_tables = parse_doc_tables(source_path, is_source=True)
    target_tables = parse_doc_tables(target_path, is_source=False)

    # 输出解析结果
    print('=== 文档解析结果 ===')
    print('源表:')
    for ttype, data in source_tables.items():
        print('  {}: {}字段'.format(ttype, len(data['fields'])))
    print('目标表:')
    for ttype, data in target_tables.items():
        print('  {}: {}字段'.format(ttype, len(data['fields'])))

    # 生成映射SQL
    output_lines = []
    output_lines.append('-- ============================================================')
    output_lines.append('-- SQL映射生成器 - 医疗领域通用版 v3.0')
    output_lines.append('-- 数据库类型: {}'.format(db_type))
    output_lines.append('-- 源表文档: {}'.format(source_path))
    output_lines.append('-- 目标表文档: {}'.format(target_path))
    output_lines.append('-- ============================================================')

    stats_summary = []

    # 按优先级处理：诊断表、手术表、主表、检验表等
    table_order = ['诊断表', '手术表', '主表', 'ICU表', '检验表', '微生物表', '中医表', '费用表', '患者表', '就诊表']

    for ttype in table_order:
        if ttype not in target_tables:
            continue

        target_fields = target_tables[ttype]['fields']
        source_fields = source_tables.get(ttype, {}).get('fields', [])

        # 诊断表、手术表可以关联主表获取额外字段
        if ttype in ['诊断表', '手术表']:
            source_fields.extend(source_tables.get('主表', {}).get('fields', []))

        # 表名映射
        source_table_name = source_tables.get(ttype, {}).get('indices', ['Unknown'])
        target_table_name = 'DOM_' + ttype.replace('表', '')

        sql_lines, total, mapped, rate = generate_sql(
            target_table_name,
            'TB_CIS_' + ttype.replace('表', ''),
            target_fields,
            source_fields,
            ttype
        )

        output_lines.extend(sql_lines)
        stats_summary.append((ttype, total, mapped, rate))

    # 添加汇总统计
    output_lines.append('-- ============================================================')
    output_lines.append('-- 映射统计汇总')
    output_lines.append('-- ============================================================')
    output_lines.append('-- | 目标表 | 字段数 | 已映射 | 映射率 |')
    for ttype, total, mapped, rate in stats_summary:
        output_lines.append('-- | {} | {} | {} | {:.1f}% |'.format(ttype, total, mapped, rate))

    # 写入文件
    with open(output_path, 'w', encoding='utf-8') as f:
        f.write('\n'.join(output_lines))

    print('\n=== 映射统计 ===')
    for ttype, total, mapped, rate in stats_summary:
        print('{}: 字段{}个, 已映射{}, 映射率{:.1f}%'.format(ttype, total, mapped, rate))
    print('\n输出文件: {}'.format(output_path))