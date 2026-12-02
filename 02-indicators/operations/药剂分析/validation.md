# 指标解析校验报告

> **专业（运营主题）**：药剂分析  
> **输入文件**：指标清单.csv  
> **标准版本**：V1.2  
> **生成日期**：2026-09-01  

---

## 一、总览

| 指标 | 数量 |
| --- | --- |
| 输出总行数（逻辑行） | 84 |
| 复合指标行 | 27 |
| 派生指标行 | 39 |
| 原子指标行 | 18 |
| 标签需求条目 | 1 |
| 修饰词新建需求 | 3 |
| 数据字典新建需求 | 0 |

> 注：本清单为"运营决策分析系统—药剂分析"既有指标向指标体系的映射，含 `SUM_HA_/RATE_HA_/AVG_HA_/AVG_/RATE_/DCNT_HA_` 聚合前缀编码与源系统 `@指标(HSIxxxx)` 引用，按"轻量修复"口径保留其既有编码与公式形态，仅修正明显缺陷并补齐配套文档。本文件无"天数"系统常量行；本轮按"孤儿/病案口径清理"删除 3 条无复合引用的悬挂行、将 1 条病案人次改走 HIS、统一 1 处单位名称（详见第八章修复记录）。

---

## 二、L1 格式校验

| 校验项 | 结果 | 说明 |
| --- | --- | --- |
| 42 列完整性 | ✅ PASS | 全部逻辑行 42 列对齐，无字段错位；无系统常量"天数"行需重写 |
| 指标编码格式 | 🟡 WARN | 聚合复合采用 `SUM_HA_/RATE_HA_/AVG_HA_/AVG_/RATE_/DCNT_HA_` 简化前缀编码，非严格 5 段式，按轻量口径保留 |
| 必填字段非空 | ✅ PASS | 复合/派生/原子行必填字段均已填写 |
| 筛选条件三段式 | ✅ PASS | 派生行筛选条件均为 DICT/TAG 格式 |
| 度量方式枚举 | ✅ PASS | AMT/CNT/DCNT/DAY 在度量方式字典内；`DDD` 已在度量方式白名单（《核心规则清单》CR-006 18 项含 DDD），受控确认 |

---

## 三、L2 字典校验

| 校验项 | 结果 | 说明 |
| --- | --- | --- |
| 业务域代码 | ✅ PASS | OP/EM/IP 均在字典内 |
| 业务场景代码 | ✅ PASS | FUL/IHR/WDI/WDO/WDT 均在字典内 |
| 业务活动代码 | ✅ PASS | CHG/REG/TRI/ADM/DIS/ORD/VST/MON/TRT 均在字典内 |
| 度量对象代码 | ✅ PASS | PAT/BED/DRUG/INC/RPTD 均在字典内 |
| 单位代码 | 🟡 WARN | UNIT_RMB/UNIT_PCT/UNIT_VISIT/UNIT_BEDDAY 在字典内；药剂专有单位 `UNIT_DDD`/`UNIT_KIND`/`UNIT_DOC_SHEET` 是否受控待确认，按既有编码保留 |
| 修饰词后缀 | 🟡 WARN | `_HDRUG`/`_CDRUG`/`_NEDL` 3 个后缀不在修饰词字典中，已标 G1，详见《修饰词新建需求清单》；`_DRUG`（line 91）疑似误标（详见第九章） |
| 原子指标复用 | ✅ PASS | 派生复用已有原子；`IP_WDO_DIS_DRUG_DDD`（出院用药DDD，出院时间口径）、`OP_FUL_ORD_DRUG_DCNT`（门诊用药品种数）、`EM_IHR_ORD_DRUG_DCNT`（急诊用药品种数）已于 V5.40 新建，G2 已清 |

---

## 四、L3 语义校验

| 校验项 | 结果 | 说明 |
| --- | --- | --- |
| 指标类型-公式一致性 | ✅ PASS | RATE/AVG 复合含比率/均值语义，SUM 复合为同质加总，DCNT_HA_ 为跨门急诊并集去重计数 |
| 单位-度量方式一致性 | ✅ PASS | 率类=UNIT_PCT、费用=UNIT_RMB、次均费用=UNIT_RMB、使用强度=UNIT_DDD、品种数=UNIT_KIND 一致 |
| 同原子一致性 | ✅ PASS | 同一原子/派生的多处物理行（含摘要行与含定义行）字段一致 |
| 主实体-度量对象一致性 | ✅ PASS | 原子/派生行主实体=度量对象 |

---

## 五、L4 MECE/血缘校验

| 校验项 | 结果 | 说明 |
| --- | --- | --- |
| 分子分母编码存在性 | ✅ PASS | 复合引用的分子/分母编码在本清单内均可找到物理行 |
| 分母复用一致性 | ✅ PASS | `SUM_HA_INC_AMT_OPEM`（门急诊费用）、`SUM_HA_INC_AMT_TOTAL`（医疗费用）、`SUM_HA_INC_AMT_DRUG`（药品费用）等作公用分子/分母口径一致 |
| 抗菌药物双口径区分 | ✅ PASS | 发生口径 `IP_WDT_TRT_DRUG_DDD_AB`/`IP_WDT_MON_BED_DAY`（实际占用床日，BED 维度）与出院口径 `IP_WDO_DIS_DRUG_DDD_AB`/`IP_WDO_DIS_PAT_DAY`（出院患者占用总床日，PAT 维度）分别自洽 |
| 跨门急诊并集去重 | ✅ PASS | `DCNT_HA_OPEM_DRUG_AB` 以并集 `|{OP_FUL_ORD_DRUG_DCNT_AB} ∪ {EM_IHR_ORD_DRUG_DCNT_AB}|` 表达，避免共用药品重复计数 |

---

## 六、Gap 汇总

| Gap 类型 | 行数 | 去重 | 详情 |
| --- | --- | --- | --- |
| G1-字典缺失:修饰词 | 18 | 3 | `_HDRUG`/`_CDRUG`/`_NEDL`，详见《修饰词新建需求清单》；另 `_DRUG`（line 91）疑似误标，未计入新建 |

> V5.40 联动：`IP_WDO_DIS_DRUG_DDD`（出院患者用药DDD，出院时间口径，与发生口径 `IP_WDT_TRT_DRUG_DDD` 区分）、`OP_FUL_ORD_DRUG_DCNT`（门诊使用药品品种数）、`EM_IHR_ORD_DRUG_DCNT`（急诊使用药品品种数）3 个原子已新建入 V5.40，`G2-原子` 已清除（备注改为"数据来源HIS（原子 V5.40 已建）"）。

---

## 七、置信度评估

| 等级 | 逻辑行 | 说明 |
| --- | --- | --- |
| 🟢 高置信 | 66 | 无 Gap 标志（含 V5.40 新建 3 个原子行） |
| 🟡 中置信 | 18 | 含 G1（修饰词待扩展，18 行） |
| 🔴 低置信 | 0 | |

---

## 八、修复记录（本次轻量修复）

| 项 | 处理 |
| --- | --- |
| "天数"系统常量行 | 本文件无 `SYS_CALENDAR_DAY_CNT`/`SYS_CALENDAR_MONTH_CNT` 行，且无 AVG_ 复合以天数为分母，**无需修复（0 处）** |
| 过时手术类 Gap 清理 | 本文件无 `SUR_IOP_OPR_SURG_DUR_INTV`（新增连台间隔时长）、`SUR_IOP_OPR_SURG_CXL`（CXL 度量方式）行，**无需清理（0 处）** |
| 指标清单.csv（V5.40 联动） | `IP_WDO_DIS_DRUG_DDD`/`OP_FUL_ORD_DRUG_DCNT`/`EM_IHR_ORD_DRUG_DCNT` 3 个原子行 Gap `G2-原子`→`/`、备注 `G2-原子`→"数据来源HIS（原子 V5.40 已建）" |
| 指标清单.csv（病案/孤儿清理） | 删除 3 条无复合引用的悬挂行：`出院患者占用总床日数（病案）`（`IP_WDO_DIS_BED_DAY` 病案版，与 HIS 版重复且复合分母用 HIS 版）、`医院感染新发病例数`（`INF_ICS_MON_PAT_CNT`，INF 域错位）、`住院手术例数`（`SUR_IOP_OPR_SURG_CNT`，SUR 域错位）；`出院患者抗菌药物使用人次` 源系统 `MAHP.HOME_PAGE`→`HIS.IP_DISCHARGE;HIS.IP_DRUG_USE`、去"（病案）"、与基药版口径对齐；`IP_WDT_TRT_DRUG_DCNT_AB`（住院使用抗菌药物品种数）定义行单位名"个"→"种" |
| 指标清单.csv（出院占床日编码统一） | 出院口径"出院占床日"由 `IP_WDO_DIS_BED_DAY`（BED 维度，误编）统一为 `IP_WDO_DIS_PAT_DAY`（PAT 维度=患者×天数，V5 权威口径，与临床目标/住院运营一致）：度量对象 BED→PAT、单位 UNIT_BEDDAY→UNIT_DAY、中文名"出院占床日"→"出院占用总床日数"，AUI（出院）分母 `AVG_IP_DIS_ABX_AUI` 同步改码；发生口径 `IP_WDT_MON_BED_DAY`（实际占用床日，真·BED 维度）保持不变 |

---

## 八补、本轮修复（2026-09-02：SUM/并集复合 19/20 回填）

| 项 | 处理 |
| --- | --- |
| SUM 复合 19/20 回填（CR-019/024） | 9 个 `SUM_HA_` 复合回填分子/分母加数编码：`_OPEM`(OP+EM)、`_DRUG`(门急诊药+住院药)、`_TOTAL`(OPEM+IP，嵌套)、`PAT_CNT_OPEM`(挂号+分诊)、`_HDRUG`、`_CDRUG`、`_NEDL`、`DRUG_DCNT_AB`(IP+门急诊品种)、`INC_AMT_AB`（各含重复展开行一并回填） |
| 并集复合 19/20 回填 | `DCNT_HA_OPEM_DRUG_AB`（门急诊抗菌药物品种数，∪并集）→`OP_FUL_ORD_DRUG_DCNT_AB`/`EM_IHR_ORD_DRUG_DCNT_AB`；字段 25 保留 `|{A} ∪ {B}|` 并集语义 |

---

## 九、待确认决策点

1. 聚合复合的简化前缀编码（`SUM_HA_/RATE_HA_/AVG_HA_/AVG_/RATE_/DCNT_HA_`）与源系统 `@指标(HSIxxxx)` 公式形态本次保留，是否需后续统一重构为严格 5 段式 + 标准 EXPR。
2. `OP_FUL_VST_PAT_CNT_DRUG`（门急诊药品使用人次，line 91）同时标 G1（修饰词 `_DRUG`）与 TAG『使用药品』：`_DRUG` 为既有修饰词，此处 G1 疑似误标，建议以标签『使用药品』落地就诊级药品使用口径（详见《标签需求清单》），并复核是否清除该 G1。
3. 药剂专有度量方式 `DDD` 与专有单位 `UNIT_DDD`/`UNIT_KIND`/`UNIT_DOC_SHEET`/`UNIT_OPER` 是否已纳入受控字典待确认；若未纳入需补字典（本次按既有编码保留）。
4. ✅ 已处理：3 个 G2-原子已于 V5.40 新建入 `原子指标清单V5.md`，Gap 已清、口径已对齐（出院 DDD 出院时间口径、门/急诊品种数 DCNT）。
