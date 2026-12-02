# 修饰词新建需求清单 — 临床营养专业_15

> **批次**：临床营养专业_15
> **标准版本**：指标解析标准_V1.2.29 + 业务域编码字典 V2.13
> **生成日期**：2026-05-11

---

## 一、已有修饰词（本批次复用）

| 后缀 | 中文名 | 来源 |
| --- | --- | --- |
| _MD | 执业医师 | 业务域编码字典 V2.9 §7.2 |
| _CPL | 投诉 | CRM_PSV 派生清单 |

## 二、新建修饰词（共 13 个）

| # | 后缀 | 中文名 | 英文 | 适用对象 | 说明 |
| --- | --- | --- | --- | --- | --- |
| 1 | _NTR | 营养科 | Nutrition Department | DOC/NUR/BED/PAT | 科室范围限定为营养科 |
| 2 | _NTR_MD | 营养科+执业医师 | Nutrition Dept + Medical Doctor | DOC | 营养科执业医师（叠加 _NTR + _MD） |
| 3 | _NTR_TECH | 营养科+技师 | Nutrition Dept + Technician | DOC | 营养科技师 |
| 4 | _TECH | 技师 | Technician | DOC | 取得相关专业技术资格的技师人员类别 |
| 5 | _NRS | 营养风险筛查完成 | Nutrition Risk Screened | PAT | 完成营养风险筛查的住院患者 |
| 6 | _NRP | 营养风险阳性 | Nutrition Risk Positive | PAT | 营养风险筛查结果为阳性 |
| 7 | _NTX | 营养治疗 | Nutrition Treatment | PAT | 接受营养治疗（膳食/肠内/肠外） |
| 8 | _NASX | 营养评估 | Nutrition Assessment | PAT | 完成营养评估 |
| 9 | _DM | 糖尿病 | Diabetes Mellitus | PAT | ICD-10 E10-E14 糖尿病诊断 |
| 10 | _INST | 胰岛素治疗 | Insulin Treatment | PAT | 住院期间使用胰岛素治疗 |
| 11 | _IDRD | 胰岛素剂量减少 | Insulin Dose Reduced | PAT | 营养治疗后胰岛素使用剂量减少 |
| 12 | _PN | 肠外营养 | Parenteral Nutrition | PAT | 通过肠外途径实施营养治疗 |
| 13 | _EN | 肠内营养 | Enteral Nutrition | PAT | 通过肠内途径实施营养治疗 |
| 14 | _DN | 膳食营养 | Dietary Nutrition | PAT | 通过膳食途径实施营养治疗 |
| 15 | _AE | 不良事件 | Adverse Event | ENC | 不良事件上报事件（QC/AEM域） |
| 16 | _NTR_AE | 营养治疗不良事件 | Nutrition Treatment Adverse Event | ENC | DICT_AE_TYPE中营养治疗不良事件分类（QC/AEM域） |
| 17 | _NTR_CPL | 营养科+投诉 | Nutrition Dept + Complaint | PAT | 营养门诊投诉（叠加 _NTR + _CPL） |

## 三、复合后缀组合（本批次使用）

| 组合后缀 | 说明 | 使用指标 |
| --- | --- | --- |
| _DM_NASX | 糖尿病+营养评估 | 糖尿病住院患者营养评估率分子 |
| _DM_NTX | 糖尿病+营养治疗 | 糖尿病住院患者营养治疗率分子 |
| _DM_INST_NTX | 糖尿病+胰岛素+营养治疗 | 胰岛素剂量减少率分母 |
| _DM_INST_NTX_IDRD | 糖尿病+胰岛素+营养治疗+剂量减少 | 胰岛素剂量减少率分子 |
| _NRP_NTX | 营养风险阳性+营养治疗 | 存在营养风险患者营养治疗率分子 |
| _NTR_AE_PN | 营养治疗不良事件+肠外营养 | 肠外营养不良事件率分子（QC/AEM域，DICT+TAG方案） |
| _NTR_AE_EN | 营养治疗不良事件+肠内营养 | 肠内营养不良事件率分子（QC/AEM域，DICT+TAG方案） |
| _NTR_AE_DN | 营养治疗不良事件+膳食营养 | 膳食营养不良事件率分子（QC/AEM域，DICT+TAG方案） |
