# 校验报告 — 资源配置与运行_00（全量批次 V2）

> **来源文件**：00_三级医院评审标准（2025年版）第一章_资源配置与运行数据指标  
> **解析标准**：指标解析标准_V1.2（V1.2.30）  
> **处理日期**：2026-05-15（V2 修订）  
> **处理范围**：全部五大类（一\~五），共 107 行输入 → 106 行输出  
> **V2 变更**：① 专业列补充章节名称；② 修正 4 个错误原子引用并补标 G2-原子

---

## 一、输入覆盖

| 章节 | 专业列值 | 输入行 | 输出行 | 指标组数 | 备注 |
| --- | --- | --- | --- | --- | --- |
| 章节 | 专业列值 | 输入行 | 输出行 | 指标组数 | 备注 |
| --- | --- | --- | --- | --- | --- |
| 一、床位配置 | 资源配置与运行-一、床位配置 | 6（rows 2-7） | 6 | 6 standalone | 均按原子/派生建模 |
| 二、卫生技术人员配备 | 资源配置与运行-二、卫生技术人员配备 | 15（rows 8-22） | 15 | 5 composite | 完整 3-row 组 |
| 三、部分科室资源配置 | 资源配置与运行-三、部分科室资源配置 | 66（rows 23-88） | 66 | 22 composite | 完整 3-row 组 |
| 四、运行指标 | 资源配置与运行-四、运行指标 | 16（rows 89-104） | 16 | 5 composite + 1 standalone | CMI 为独立指标 |
| 五、科研指标 | 资源配置与运行-五、科研指标 | 3（rows 105-107） | 3 | 1 composite | — |
| **合计** | — | **106** | **106** | **35 组** | — |

---

## 二、L1 — 格式完整性

| 检查项 | 结果 |
| --- | --- |
| 42 列完整性 | ✅ 全部 106 行 × 42 列 |
| 必填字段非空 | ✅ 所有必填字段均有值 |
| 指标编码唯一性 | ✅ 无重复（注：复用指标如 IP_WDI_ADM_BED_S_DCNT 出现多次属正常分母复用） |
| 指标类型合法 | ✅ 原子/派生/复合三值 |
| 复合指标分子分母编码 | ✅ 28 个复合行均有合法分子/分母编码 |

---

## 三、L2 — 字典对齐

| 检查项 | 结果 | 详情 |
| --- | --- | --- |
| 业务域编码 | ✅ | HR/IP/SUR/COST/FIN/PA/EDU 均在字典 |
| 业务场景编码 | ✅ | HCM/WDI/WDT/WDO/IOP/CCA/DRC/KPA/TED 均在字典 |
| 业务活动编码 | ✅ | MGT/ADM/MON/OPR/DIS/CHG 均在字典 |
| 度量对象编码 | ⚠️ 1 项缺失 | INST（机构）未在 IP 域对象列表中 → 已标 G1 |
| 度量方式编码 | ✅ | S_DCNT/CNT/DAY/AMT/IDX 均在字典 |
| UNIT_CODE | ✅ | UNIT_PERSON/UNIT_BED/UNIT_VISIT/UNIT_OPER/UNIT_BEDDAY/UNIT_RMB/UNIT_INDEX/UNIT_EACH/UNIT_PCT/UNIT_RATIO 均在字典 |
| 修饰词后缀 | ⚠️ 30 项缺失 | 详见下方 Gap 汇总 |

---

## 四、L3 — 原子指标复用

| 检查项 | 结果 |
| --- | --- |
| V5 原子命中 | IP_WDI_ADM_BED_S_DCNT, HR_HCM_MGT_DOC_S_DCNT, HR_HCM_MGT_NUR_S_DCNT, IP_WDT_MON_BED_DAY, IP_WDI_ADM_BED_DAY, IP_WDO_DIS_PAT_CNT, SUR_IOP_OPR_PAT_CNT, SUR_IOP_OPR_SURG_CNT, COST_CCA_MGT_CST_AMT, FIN_DRC_CHG_INC_AMT, EDU_TED_MGT_ITM_AMT — 共 11 个原子在 V5 中存在 |
| V5 派生命中 | HR_HCM_MGT_DOC_S_DCNT_MD（执业医师数）, COST_CCA_MGT_CST_AMT_LAB（人员经费）— 共 2 个已有派生复用 |
| G2-原子（需新建，7 项） | 详见 §6.2 |
| V2 修正说明 | 4 个派生指标原引用了概念不匹配的原子（核定≠开放、费用≠收入、成果转化≠科教经费），已清除错误引用并补标 G2-原子 |

---

## 五、L4 — 业务口径一致性

| 检查项 | 结果 |
| --- | --- |
| 共享分母一致性（§13.6） | ✅ 同一分母指标在不同复合组中定义、编码、字段完全一致 |
| RATE 占比/比率分类 | ✅ 含 ×100% 的指标使用 UNIT_PCT，纯比值使用 UNIT_RATIO |
| 分析维度交集 | ✅ 复合指标维度为分子∩分母维度 |
| 人员单一事实源 | ✅ 所有人员指标均从 HR_HCM_MGT 建基准，未在业务域重复建原子 |

---

## 六、Gap 标志汇总

### 6.1 G1-字典缺失:修饰词（30 项）

| # | 后缀 | 含义 | 触发指标编码 |
| --- | --- | --- | --- |
| 1 | `_HTP` | 卫生技术人员 | HR_HCM_MGT_DOC_S_DCNT_HTP |
| 2 | `_WARD` | 病区 | HR_HCM_MGT_NUR_S_DCNT_WARD |
| 3 | `_IPC` | 感染管理专职 | HR_HCM_MGT_DOC_S_DCNT_IPC |
| 4 | `_PHARM` | 药学专业 | HR_HCM_MGT_DOC_S_DCNT_PHARM |
| 5 | `_APPR` | 核定 | IP_WDI_ADM_BED_S_DCNT_APPR |
| 6 | `_MAIN` | 主院区 | IP_WDI_ADM_BED_S_DCNT_MAIN |
| 7 | `_BRANCH` | 分院区 | IP_WDI_ADM_INST_S_DCNT_BRANCH |
| 8 | `_DELTA` | 评审周期新增 | IP_WDI_ADM_BED_S_DCNT_DELTA |
| 9 | `_PED` | 儿科 | HR_HCM_MGT_DOC_S_DCNT_PED |
| 10 | `_PSY` | 精神科 | HR_HCM_MGT_DOC_S_DCNT_PSY |
| 11 | `_EMFIX` | 急诊固定 | HR_HCM_MGT_DOC_S_DCNT_EMFIX |
| 12 | `_EM` | 急诊 | HR_HCM_MGT_DOC_S_DCNT_EM |
| 13 | `_ICU` | 重症医学科 | IP_WDI_ADM_BED_S_DCNT_ICU |
| 14 | `_ANES` | 麻醉科 | HR_HCM_MGT_DOC_S_DCNT_ANES |
| 15 | `_GADAVG` | 日均全麻 | SUR_IOP_OPR_SURG_CNT_GADAVG |
| 16 | `_ANESFIX` | 麻醉科固定 | HR_HCM_MGT_DOC_S_DCNT_ANESFIX |
| 17 | `_SURFIX` | 手术科室固定 | HR_HCM_MGT_DOC_S_DCNT_SURFIX |
| 18 | `_ANESNUR` | 麻醉护士 | HR_HCM_MGT_NUR_S_DCNT_ANESNUR |
| 19 | `_TCM` | 中医科 | IP_WDI_ADM_BED_S_DCNT_TCM |
| 20 | `_TCMMD` | 中医类别医师 | HR_HCM_MGT_DOC_S_DCNT_TCMMD |
| 21 | `_REHAB` | 康复医学科 | IP_WDI_ADM_BED_S_DCNT_REHAB |
| 22 | `_REHABTH` | 康复师 | HR_HCM_MGT_DOC_S_DCNT_REHABTH |
| 23 | `_INFFIX` | 感染性疾病科固定 | HR_HCM_MGT_DOC_S_DCNT_INFFIX |
| 24 | `_INFDEPT` | 感染性疾病科 | HR_HCM_MGT_DOC_S_DCNT_INFDEPT |
| 25 | `_INFCONV` | 可转换感染性疾病 | IP_WDI_ADM_BED_S_DCNT_INFCONV |
| 26 | `_DISCH` | 出院 | SUR_IOP_OPR_PAT_CNT_DISCH |
| 27 | `_L4` | 四级手术 | SUR_IOP_OPR_PAT_CNT_L4 |
| 28 | `_BIZ` | 业务活动 | FIN_DRC_CHG_INC_AMT_BIZ |
| 29 | `_CMI` | 病例组合指数 | PA_KPA_MGT_PAT_IDX_CMI |
| 30 | `_TECHCONV` | 科技成果转化 | EDU_TED_MGT_ITM_AMT_TECHCONV |

### 6.2 G2-原子（需新建原子，7 项）

| # | 建议编码 | 建议名称 | 说明 | 触发行 |
| --- | --- | --- | --- | --- |
| 1 | SUR_IOP_OPR_EQP_S_DCNT | 手术室间数 | 手术室/手术台实际开放数量（时点快照） | Row 46, 55 |
| 2 | PA_KPA_MGT_PAT_IDX_CMI | 病例组合指数 | DRG-CMI 外部平台导入值 | Row 104 |
| 3 | IP_WDI_ADM_INST_S_DCNT | 院区数量 | 医院院区数量（时点快照） | Row 6 |
| 4 | （待定）核定床位数原子 | 核定床位数 | 卫生行政部门核定的编制床位数，与"开放床位数"概念及数据来源不同 | Row 2 |
| 5 | （待定）核定床日数原子 | 核定床位总床日数 | 基于核定床位计算的总床日数，与"开放床日数"概念不同 | Row 94 |
| 6 | （待定）医疗活动费用原子 | 医疗活动费用 | 包括业务活动费用、管理费用、经营费用等医疗运营总费用，属费用/成本概念，与"医疗收入金额"(FIN_DRC_CHG_INC_AMT)的收入概念完全不同 | Row 100 |
| 7 | （待定）科技成果转化金额原子 | 科技成果转化金额 | 科研成果转化合同/协议成交到账金额，属技术转化收入，与"科教经费金额"(EDU_TED_MGT_ITM_AMT)的科教投入概念完全不同 | Row 106 |

### 6.3 G1-字典缺失:对象（1 项）

| # | 对象码 | 含义 | 所在域 |
| --- | --- | --- | --- |
| 1 | INST | 机构/院区 | IP（建议迁至 ORG 或 HR） |

---

## 七、待确认项

| # | 项目 | 说明 | 建议 |
| --- | --- | --- | --- |
| 1 | "本评审周期内新增量" 建模 | 原文含三项新增量（总床位/单体院区/分院区），当前仅建模总床位数新增量 | 如需三项独立建模，需拆为 3 行 |
| 2 | "日均全麻手术台次" 分母 | 日均=全麻台次/工作天数，属嵌套计算 | 当前作为单一派生处理，日均逻辑在业务口径描述 |
| 3 | CMI 域归属 | 当前归入 PA（绩效考核），也可考虑 QC（质量控制）或 IP（住院诊疗） | 建议评审确定 |
| 4 | 科研成果转化 ×100 系数 | 发文公式含 ×100（每百人），当前以 RATE 建模并在备注标注 | 展示层需按每百人换算 |
| 5 | 科研分母卫技人员口径 | 发文说明"含行政职能科室医药护技"，与卫技人员配备章节口径略有差异 | 已在备注标注差异 |

---

## 八、数据概览

| 指标类型 | 行数 |
| --- | --- |
| 原子 | 17 |
| 派生 | 61 |
| 复合 | 28 |
| **合计** | **106** |

| 涉及域 | 行数 |
| --- | --- |
| HR（人力资本） | 45 |
| IP（住院诊疗） | 37 |
| SUR（手术与麻醉） | 9 |
| FIN（财务与营收） | 1 |
| COST（成本核算） | 1 |
| PA（绩效考核） | 1 |
| EDU（科教管理） | 1 |
| 复合行（无域） | 28 |
