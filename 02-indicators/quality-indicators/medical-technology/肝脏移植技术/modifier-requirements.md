# 修饰词新建需求清单 — 肝脏移植技术（#17）

> **来源**：指标解析阶段 G1-字典缺失:修饰词 自动汇入
> **生成日期**：2026-05-13

---

## 需新增的修饰词后缀

以下后缀在《业务域编码字典 V2.15》§七 中不存在，需评审后纳入字典：

| # | 后缀代码 | 建议中文名 | 使用场景 | 引用编码示例 |
| --- | --- | --- | --- | --- |
| 1 | `_LTX` | 肝脏移植手术 | 肝脏移植手术患者群体限定 | D_IP_WDO_DIS_PAT_CNT_LTX |
| 2 | `_LTX_HCC` | 肝脏移植手术+肝癌诊断 | 肝癌肝脏移植受者 | D_IP_WDO_DIS_PAT_CNT_LTX_HCC |
| 3 | `_LTX_HCC_SGL5` | 肝脏移植手术+肝癌+单发肿瘤≤5cm | 单发肿瘤直径≤5cm | D_IP_WDO_DIS_PAT_CNT_LTX_HCC_SGL5 |
| 4 | `_LTX_HCC_MLT33` | 肝脏移植手术+肝癌+多发肿瘤≤3个≤3cm | 多发肿瘤符合Milan标准 | D_IP_WDO_DIS_PAT_CNT_LTX_HCC_MLT33 |
| 5 | `_LTX_CIT6H` | 肝脏移植手术+冷缺血≤6h | 冷缺血时间≤6小时 | D_IP_WDO_DIS_PAT_CNT_LTX_CIT6H |
| 6 | `_LTX_CIT6_12H` | 肝脏移植手术+6h<冷缺血≤12h | 冷缺血时间6-12小时 | D_IP_WDO_DIS_PAT_CNT_LTX_CIT6_12H |
| 7 | `_LTX_CIT12H` | 肝脏移植手术+冷缺血>12h | 冷缺血时间>12小时 | D_IP_WDO_DIS_PAT_CNT_LTX_CIT12H |
| 8 | `_LTX_AHP60` | 肝脏移植手术+无肝期≤60min | 无肝期≤60分钟 | D_IP_WDO_DIS_PAT_CNT_LTX_AHP60 |
| 9 | `_LTX_AHP60_120` | 肝脏移植手术+60min<无肝期≤120min | 无肝期60-120分钟 | D_IP_WDO_DIS_PAT_CNT_LTX_AHP60_120 |
| 10 | `_LTX_AHP120` | 肝脏移植手术+无肝期>120min | 无肝期>120分钟 | D_IP_WDO_DIS_PAT_CNT_LTX_AHP120 |
| 11 | `_LTX_OPT6H` | 肝脏移植手术+手术时间≤6h | 手术时间≤6小时 | D_IP_WDO_DIS_PAT_CNT_LTX_OPT6H |
| 12 | `_LTX_OPT6_10H` | 肝脏移植手术+6h<手术时间≤10h | 手术时间6-10小时 | D_IP_WDO_DIS_PAT_CNT_LTX_OPT6_10H |
| 13 | `_LTX_OPT10H` | 肝脏移植手术+手术时间>10h | 手术时间>10小时 | D_IP_WDO_DIS_PAT_CNT_LTX_OPT10H |
| 14 | `_LTX_ADL` | 肝脏移植手术+成人 | 成人（≥18岁）患者 | D_IP_WDO_DIS_PAT_CNT_LTX_ADL |
| 15 | `_LTX_ADL_BLD2K` | 肝脏移植手术+成人+术中出血≥2000ml | 成人术中大出血 | D_IP_WDO_DIS_PAT_CNT_LTX_ADL_BLD2K |
| 16 | `_LTX_EAD` | 肝脏移植手术+术后EAD | 术后早期肝功能不全 | D_IP_WDO_DIS_PAT_CNT_LTX_EAD |
| 17 | `_LTX_REOP` | 肝脏移植手术+非计划二次手术 | 术后非计划再手术 | D_IP_WDO_DIS_PAT_CNT_LTX_REOP |
| 18 | `_LTX_VASC1W` | 肝脏移植手术+术后1周内血管并发症 | 术后1周血管并发症 | D_IP_WDO_DIS_PAT_CNT_LTX_VASC1W |
| 19 | `_LTX_VASC1M` | 肝脏移植手术+术后1月内血管并发症 | 术后1月血管并发症 | D_IP_WDO_DIS_PAT_CNT_LTX_VASC1M |
| 20 | `_LTX_VASC3M` | 肝脏移植手术+术后3月内血管并发症 | 术后3月血管并发症 | D_IP_WDO_DIS_PAT_CNT_LTX_VASC3M |
| 21 | `_LTX_REJ1W` | 肝脏移植手术+术后1周内排斥反应 | 术后1周排斥反应 | D_IP_WDO_DIS_PAT_CNT_LTX_REJ1W |
| 22 | `_LTX_REJ1M` | 肝脏移植手术+术后1月内排斥反应 | 术后1月排斥反应 | D_IP_WDO_DIS_PAT_CNT_LTX_REJ1M |
| 23 | `_LTX_REJ6M` | 肝脏移植手术+术后6月内排斥反应 | 术后6月排斥反应 | D_IP_WDO_DIS_PAT_CNT_LTX_REJ6M |
| 24 | `_LTX_REJ1Y` | 肝脏移植手术+术后1年内排斥反应 | 术后1年排斥反应 | D_IP_WDO_DIS_PAT_CNT_LTX_REJ1Y |
| 25 | `_LTX_BIL1M` | 肝脏移植手术+术后1月内胆道并发症 | 术后1月胆道并发症 | D_IP_WDO_DIS_PAT_CNT_LTX_BIL1M |
| 26 | `_LTX_BIL6M` | 肝脏移植手术+术后6月内胆道并发症 | 术后6月胆道并发症 | D_IP_WDO_DIS_PAT_CNT_LTX_BIL6M |
| 27 | `_LTX_BIL1Y` | 肝脏移植手术+术后1年内胆道并发症 | 术后1年胆道并发症 | D_IP_WDO_DIS_PAT_CNT_LTX_BIL1Y |
| 28 | `_LTX_MDR1W` | 肝脏移植手术+术后1周内耐药菌感染 | 术后1周耐药菌感染 | D_IP_WDO_DIS_PAT_CNT_LTX_MDR1W |
| 29 | `_LTX_MDR1M` | 肝脏移植手术+术后1月内耐药菌感染 | 术后1月耐药菌感染 | D_IP_WDO_DIS_PAT_CNT_LTX_MDR1M |
| 30 | `_LTX_MDR6M` | 肝脏移植手术+术后6月内耐药菌感染 | 术后6月耐药菌感染 | D_IP_WDO_DIS_PAT_CNT_LTX_MDR6M |
| 31 | `_LTX_MDR1Y` | 肝脏移植手术+术后1年内耐药菌感染 | 术后1年耐药菌感染 | D_IP_WDO_DIS_PAT_CNT_LTX_MDR1Y |
| 32 | `_LTX_30D` | 肝脏移植手术+术后30天内 | 术后30天内全因死亡 | D_IP_WDO_DTH_PAT_CNT_LTX_30D |
| 33 | `_LTX_BEN_SUR1Y` | 肝脏移植手术+良性肝病+术后1年存活 | 良性肝病术后1年随访存活 | D_IP_IFW_VST_PAT_CNT_LTX_BEN_SUR1Y |
| 34 | `_LTX_BEN_SUR3Y` | 肝脏移植手术+良性肝病+术后3年存活 | 良性肝病术后3年随访存活 | D_IP_IFW_VST_PAT_CNT_LTX_BEN_SUR3Y |
| 35 | `_LTX_BEN_SUR5Y` | 肝脏移植手术+良性肝病+术后5年存活 | 良性肝病术后5年随访存活 | D_IP_IFW_VST_PAT_CNT_LTX_BEN_SUR5Y |
| 36 | `_LTX_BEN_1Y` | 肝脏移植手术+良性肝病+术后满1年 | 良性肝病术后满1年随访分母 | D_IP_IFW_SCH_PAT_CNT_LTX_BEN_1Y |
| 37 | `_LTX_BEN_3Y` | 肝脏移植手术+良性肝病+术后满3年 | 良性肝病术后满3年随访分母 | D_IP_IFW_SCH_PAT_CNT_LTX_BEN_3Y |
| 38 | `_LTX_BEN_5Y` | 肝脏移植手术+良性肝病+术后满5年 | 良性肝病术后满5年随访分母 | D_IP_IFW_SCH_PAT_CNT_LTX_BEN_5Y |
| 39 | `_LTX_HCC_SUR1Y` | 肝脏移植手术+肝癌+术后1年存活 | 肝癌术后1年随访存活 | D_IP_IFW_VST_PAT_CNT_LTX_HCC_SUR1Y |
| 40 | `_LTX_HCC_SUR3Y` | 肝脏移植手术+肝癌+术后3年存活 | 肝癌术后3年随访存活 | D_IP_IFW_VST_PAT_CNT_LTX_HCC_SUR3Y |
| 41 | `_LTX_HCC_SUR5Y` | 肝脏移植手术+肝癌+术后5年存活 | 肝癌术后5年随访存活 | D_IP_IFW_VST_PAT_CNT_LTX_HCC_SUR5Y |
| 42 | `_LTX_HCC_1Y` | 肝脏移植手术+肝癌+术后满1年 | 肝癌术后满1年随访分母 | D_IP_IFW_SCH_PAT_CNT_LTX_HCC_1Y |
| 43 | `_LTX_HCC_3Y` | 肝脏移植手术+肝癌+术后满3年 | 肝癌术后满3年随访分母 | D_IP_IFW_SCH_PAT_CNT_LTX_HCC_3Y |
| 44 | `_LTX_HCC_5Y` | 肝脏移植手术+肝癌+术后满5年 | 肝癌术后满5年随访分母 | D_IP_IFW_SCH_PAT_CNT_LTX_HCC_5Y |
| 45 | `_LTX_HCC_DFS1Y` | 肝脏移植手术+肝癌+术后1年无瘤存活 | 肝癌术后1年无瘤存活 | D_IP_IFW_VST_PAT_CNT_LTX_HCC_DFS1Y |
| 46 | `_LTX_HCC_DFS3Y` | 肝脏移植手术+肝癌+术后3年无瘤存活 | 肝癌术后3年无瘤存活 | D_IP_IFW_VST_PAT_CNT_LTX_HCC_DFS3Y |
| 47 | `_LTX_HCC_DFS5Y` | 肝脏移植手术+肝癌+术后5年无瘤存活 | 肝癌术后5年无瘤存活 | D_IP_IFW_VST_PAT_CNT_LTX_HCC_DFS5Y |
| 48 | `_LTX_COMPL` | 肝脏移植手术+数据完整度 | 上报数据完整度评分 | D_QC_NQI_RPT_PAT_IDX_LTX_COMPL |
| 49 | `_LTX_TIMELY` | 肝脏移植手术+72小时内及时报送 | 72小时内及时报送数据 | D_QC_NQI_RPT_PAT_CNT_LTX_TIMELY |
| 50 | `_LTX_TRUTH` | 肝脏移植手术+数据真实性 | 数据真实性评分 | D_QC_NQI_RPT_PAT_IDX_LTX_TRUTH |
| 51 | `_LTX_FU_EFF` | 肝脏移植手术+有效随访达成 | 有效随访达成比之和 | D_IP_IFW_VST_PAT_IDX_LTX_FU_EFF |
| 52 | `_LTX_FU_DONE` | 肝脏移植手术+有效随访完成 | 完成有效随访次数 | D_IP_IFW_VST_PAT_CNT_LTX_FU_DONE |
| 53 | `_LTX_FU_PLAN` | 肝脏移植手术+应完成有效随访 | 应完成有效随访次数 | D_IP_IFW_SCH_PAT_CNT_LTX_FU_PLAN |
| 54 | `_LTX_LTFU` | 肝脏移植手术+受者失访 | 受者失访 | D_IP_IFW_VST_PAT_CNT_LTX_LTFU |

---

## 建议处理

1. **`_LTX`** 为基础移植手术限定后缀，与心脏移植 `_HTX` 同级，属通用器官移植系列（`_HTX` 心脏 / `_LTX` 肝脏 / `_PLTX` 肺脏 / `_RTX` 肾脏），支撑 4 个移植专业（#16-#19）共用。
2. **疾病限定后缀** `_HCC`（肝癌）、`_BEN`（良性肝病）、`_ADL`（成人）建议设计为通用疾病/人群限定后缀，可被其他专业复用。
3. **手术指标后缀** `_CIT`（冷缺血时间）、`_AHP`（无肝期）、`_OPT`（手术时间）为肝脏移植特有手术参数，建议归入肝脏移植专用后缀组。
4. **并发症时间窗口后缀** `_VASC`/`_REJ`/`_BIL`/`_MDR` + 时间段（`1W`/`1M`/`3M`/`6M`/`1Y`）建议拆分为"并发症类型"+"时间窗口"两级组合，提高后缀复用性。
5. **存活率相关后缀**（`_SUR1Y`/`_DFS1Y` 等）与心脏移植 `_SUR30D`/`_SUR1Y` 等保持一致命名规则。
6. **QC 域后缀** `_COMPL`/`_TIMELY`/`_TRUTH` 与心脏移植 QC 后缀保持一致，其中 `_TRUTH` 为肝脏移植新增。
7. 时间窗口后缀（`_1Y`/`_3Y`/`_5Y`）可与心脏移植通用随访时间窗口后缀合并管理。
