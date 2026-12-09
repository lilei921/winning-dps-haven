# -*- coding: utf-8 -*-
import docx, sys, io
sys.stdout = io.TextIOWrapper(sys.stdout.buffer, encoding='utf-8')

PINYIN_MAP = {
    'JZLSH': ['JZLSH', 'ZYJZLSH', 'ZYJSZLH'],
    'YLJG': ['YLJGDM'], 'BAH': ['BAH', 'ZYBAH'], 'PATID': ['SFZ'],
    'HZXM': ['XM', 'HZXM'], 'BRNL': ['NLS'], 'CARDNO': ['KH'], 'ZYCS': ['ZYCS'],
    'RYBQ': ['RYBQ'], 'CYBF': ['CYBF'], 'CH': ['CH'],
    'GZDW': ['GZDW'], 'DWDH': ['GZDWDH'], 'DWDZ': ['GZDWDZ'], 'DWYB': ['GZDWYB'],
    'HKDZ': ['HKDZ'], 'JZDZ': ['JZD', 'XZZYDZ'], 'HKYB': ['HKYB'],
    'LXRXM': ['LXRXM'], 'LXRDH': ['LXRDH', 'LXDH'], 'RYSJ': ['RYSJ'], 'CYSJ': ['CYSJ'],
    'RYKS': ['RYKSBM', 'RYKSMC'], 'CYKS': ['CYKSBM', 'CYKSMC'],
    'ZFY': ['ZFY'], 'XYF': ['XYF'], 'QTF': ['QTF', 'YLFWF', 'KFF'],
    'KJYW': ['KJYWF', 'KJYWFY'], 'MZ': ['MZDM', 'MZMC'], 'GJ': ['GJDM', 'GJMC'],
    'HY': ['HYZKDM', 'HYZKMC'], 'ZY': ['ZYBM', 'ZYMC'], 'XB': ['XBDM', 'XBMC'],
    'CSRQ': ['CSNY'], 'ZJHM': ['SFZ'], 'QZRQ': ['QZRQ'], 'CGCS': ['CGCS', 'QJCS'],
    'YWGM': ['YWGMBZ'], 'XSE': ['XSECSTZ', 'XSERYTZ'],
    'FZRY': ['FZRYSGH'], 'ZRY': ['ZRYSGH'], 'JXY': ['JXYSGH'], 'SXY': ['SXYSGH'], 'BMY': ['BMYGH'],
    'JLZT': ['XGBZ'], 'JLSCSJ': ['SJSCSJ'], 'BLH': ['BLH'],
    'ZDLX': ['ZDLXDM'], 'JBZD': ['JBZDDM', 'JBZDMC'], 'ZYZD': ['ZYZDBZ'],
    'SSJLBH': ['SSJLBH'], 'SSCZRQ': ['SSCZRQ'], 'SSKSSJ': ['MZKSSJ'], 'SSJSSJ': ['MZJSSJ'],
    'SSCZ': ['SSCZDM', 'SSCZMC'], 'SSZ': ['SSZXM'], 'ZDYS': ['SSZXM'],
    'DYZS': ['SSYZXM'], 'DEZS': ['SSEZXM'], 'MZFS': ['MZFFDM', 'MZFFMC'],
    'MZYS': ['MJYSXM'], 'SSDJ': ['SSJBD'], 'QKYHDJ': ['SSQKYHDJDM', 'SSQKYHDJMC'],
    'MGMZYSFJ': ['MGMZYSFJDM', 'MGMZYSFJMC'], 'ZCBZ': ['ZCBZ'],
}

def match(target, sources):
    t = target.upper().replace('_', '').replace(' ', '')
    if t in sources: return t, '精确映射'
    if t.endswith('DM'):
        base = t[:-2]
        for sf in sources:
            if sf.upper().endswith('DM') and base in sf.upper().replace('DM', '').replace('_', ''):
                return sf, '语义映射'
    if t.endswith('MC'):
        base = t[:-2]
        for sf in sources:
            if sf.upper().endswith('MC') and base in sf.upper().replace('MC', '').replace('_', ''):
                return sf, '语义映射'
    for k, v in PINYIN_MAP.items():
        if k in t:
            for s in v:
                for sf in sources:
                    if s.upper() in sf.upper(): return sf, '语义映射'
    for sf in sources:
        if sf.upper().replace('_', '') in t or t in sf.upper().replace('_', ''): return sf, '模糊映射'
    return None, '无法映射'

def extract_source(doc, indices):
    fields = {}
    for i in indices:
        if i < len(doc.tables):
            for row in doc.tables[i].rows:
                cells = [c.text.strip().replace('\n', '').replace(' ', '') for c in row.cells]
                if len(cells) >= 3 and cells[2] and cells[2] not in ['字段名', '数据项', '']:
                    fn, fd = cells[2], cells[1]
                    if fn not in fields: fields[fn.upper()] = {'name': fn, 'desc': fd}
    return fields

def extract_target(doc, indices, exclude):
    fields, seen = {}, set()
    for i in indices:
        if i < len(doc.tables):
            for row in doc.tables[i].rows:
                cells = [c.text.strip().replace('\n', '').replace(' ', '') for c in row.cells]
                if len(cells) >= 2 and cells[0]:
                    fn, fd = cells[0], cells[1] if len(cells) > 1 else ''
                    fn_clean = fn.replace(' ', '')
                    if fn_clean not in seen and fn_clean not in ['代码', '名称', '数据类型']:
                        if not any(kw in fn_clean.lower() for kw in exclude):
                            fields[fn_clean] = {'name': fn, 'desc': fd}
                            seen.add(fn_clean)
    return fields

if __name__ == '__main__':
    import argparse
    parser = argparse.ArgumentParser()
    parser.add_argument('--source', required=True)
    parser.add_argument('--target', required=True)
    parser.add_argument('--output', required=True)
    parser.add_argument('--scan', action='store_true')
    args = parser.parse_args()

    source_doc = docx.Document(args.source)
    target_doc = docx.Document(args.target)

    if args.scan:
        print('\n=== 源文档结构 ===')
        for i, t in enumerate(source_doc.tables):
            key_fields = []
            for r in t.rows[1:min(3, len(t.rows))]:
                c = [x.text.strip()[:20] for x in r.cells]
                if len(c) >= 3 and c[2]: key_fields.append(c[2])
            print(f'表格{i}: {len(t.rows)}行, 关键字段: {key_fields[:3]}')
        print('\n=== 目标文档结构 ===')
        for i, t in enumerate(target_doc.tables):
            key_fields = []
            for r in t.rows[1:min(3, len(t.rows))]:
                c = [x.text.strip()[:20] for x in r.cells]
                if len(c) >= 2 and c[0]: key_fields.append(c[0])
            print(f'表格{i}: {len(t.rows)}行, 关键字段: {key_fields[:3]}')
        sys.exit(0)

    source_main = extract_source(source_doc, list(range(1, 12)))
    source_diag = extract_source(source_doc, [13, 14])
    source_oper = extract_source(source_doc, [16, 17])
    target_main = extract_target(target_doc, list(range(12)), ['zd', 'ss', 'mz', 'zl', 'icu'])
    target_diag = extract_target(target_doc, [16, 17], [])
    target_oper = extract_target(target_doc, [13, 14, 15], [])

    output = ['-- 深圳市标准 -> WinningCDR SQL映射']

    output.append('-- 一、诊断表 ' + str(len(target_diag)) + '字段')
    output.append('SELECT')
    diag_mapped = 0
    diag_specials = {'zdlb': ("CASE WHEN a.ZDLXQF='1' THEN '1' WHEN a.ZDLXQF='2' THEN '2' WHEN a.ZDLXQF='3' THEN '3' ELSE NULL END", '推导'),
                     'zdlbmc': ("CASE WHEN a.ZDLXQF='1' THEN '中医病名' WHEN a.ZDLXQF='2' THEN '中医证候' WHEN a.ZDLXQF='3' THEN '西医' ELSE NULL END", '推导'),
                     'zdxh': ('ROW_NUMBER() OVER(PARTITION BY a.ZYJZLSH ORDER BY a.ZYZDBZ DESC, a.SSJLBH)', '计算'),
                     'id': ('a.SSJLBH', '语义')}
    for fn, tf in target_diag.items():
        src, mt = match(fn, list(source_diag.keys()))
        if fn in diag_specials:
            output.append('    ' + diag_specials[fn][0] + ' AS ' + fn + ', ---' + diag_specials[fn][1] + '映射')
            diag_mapped += 1
        elif src:
            output.append('    a.' + source_diag[src]['name'] + ' AS ' + tf['name'] + ', ---' + mt)
            diag_mapped += 1
        else:
            output.append('    NULL AS ' + tf['name'] + ', ---无法映射:' + tf['desc'])
    output.append('FROM TB_CIS_EMR_DIAGNOSIS a;')

    output.append('-- 二、手术表 ' + str(len(target_oper)) + '字段')
    output.append('SELECT')
    oper_mapped = 0
    oper_specials = {'id': 'SSJLBH', 'jzlsh': 'ZYJSZLH', 'sssxh': 'SSJLBH',
                     'sskssj': 'MZKSSJ', 'ssjssj': 'MZJSSJ',
                     'zdysmc': 'SSZXM', 'dyzsmc': 'SSYZXM', 'dezsmc': 'SSEZXM',
                     'mzfsdm': 'MZFFDM', 'mzfsmc': 'MZFFMC', 'mzysmc': 'MJYSXM', 'ssdjdm': 'SSJBD'}
    for fn, tf in target_oper.items():
        src, mt = match(fn, list(source_oper.keys()))
        if fn in oper_specials:
            output.append('    a.' + oper_specials[fn] + ' AS ' + tf['name'] + ', ---语义映射')
            oper_mapped += 1
        elif src:
            output.append('    a.' + source_oper[src]['name'] + ' AS ' + tf['name'] + ', ---' + mt)
            oper_mapped += 1
        else:
            output.append('    NULL AS ' + tf['name'] + ', ---无法映射:' + tf['desc'])
    output.append('FROM TB_CIS_EMR_OPERAT a;')

    output.append('-- 三、主表 ' + str(len(target_main)) + '字段')
    output.append('SELECT')
    main_mapped = 0
    for fn, tf in target_main.items():
        src, mt = match(fn, list(source_main.keys()))
        if src:
            output.append('    a.' + source_main[src]['name'] + ' AS ' + tf['name'] + ', ---' + mt)
            main_mapped += 1
        else:
            output.append('    NULL AS ' + tf['name'] + ', ---无法映射:' + tf['desc'])
    output.append('FROM TB_CIS_Main a;')

    dr = round(diag_mapped/len(target_diag)*100, 1) if target_diag else 0
    or_ = round(oper_mapped/len(target_oper)*100, 1) if target_oper else 0
    mr = round(main_mapped/len(target_main)*100, 1) if target_main else 0
    output.append('-- 统计: 诊断' + str(diag_mapped) + '/' + str(len(target_diag)) + '=' + str(dr) + '%')
    output.append('-- 统计: 手术' + str(oper_mapped) + '/' + str(len(target_oper)) + '=' + str(or_) + '%')
    output.append('-- 统计: 主表' + str(main_mapped) + '/' + str(len(target_main)) + '=' + str(mr) + '%')

    with open(args.output, 'w', encoding='utf-8') as f:
        f.write('\n'.join(output))

    print('诊断表: ' + str(len(target_diag)) + '字段, 映射' + str(diag_mapped) + ', 率' + str(dr) + '%')
    print('手术表: ' + str(len(target_oper)) + '字段, 映射' + str(oper_mapped) + ', 率' + str(or_) + '%')
    print('主表: ' + str(len(target_main)) + '字段, 映射' + str(main_mapped) + ', 率' + str(mr) + '%')
    print('文件: ' + args.output)