# 修饰词新建需求清单 — 心脏移植技术（#16）

> **来源**：指标解析阶段 G1-字典缺失:修饰词 自动汇入
> **生成日期**：2026-05-12

---

## 需新增的修饰词后缀

以下后缀在《业务域编码字典 V2.15》§七 中不存在，需评审后纳入字典：

| # | 后缀代码 | 建议中文名 | 使用场景 | 引用编码示例 |
| --- | --- | --- | --- | --- |
| 1 | `_HTX` | 心脏移植手术 | 心脏移植手术患者群体限定 | D_IP_WDO_DIS_PAT_CNT_HTX |
| 2 | `_HTX_ETH` | 心脏移植手术+伦理委员会通过 | 术前伦理审批通过 | D_IP_WDO_DIS_PAT_CNT_HTX_ETH |
| 3 | `_HTX_IPAP` | 心脏移植手术+术前有创肺动脉压监测 | 术前有创肺动脉压监测 | D_IP_WDO_DIS_PAT_CNT_HTX_IPAP |
| 4 | `_HTX_CPET` | 心脏移植手术+术前CPET检查 | 术前心肺运动试验检查 | D_IP_WDO_DIS_PAT_CNT_HTX_CPET |
| 5 | `_HTX_ISC6H` | 心脏移植手术+供体缺血≤6小时 | 供体心脏缺血时间≤6小时 | D_IP_WDO_DIS_PAT_CNT_HTX_ISC6H |
| 6 | `_HTX_ECMO` | 心脏移植手术+ECMO使用 | 术中或术后使用ECMO | D_IP_WDO_DIS_PAT_CNT_HTX_ECMO |
| 7 | `_HTX_IABP` | 心脏移植手术+IABP使用 | 术中或术后使用IABP | D_IP_WDO_DIS_PAT_CNT_HTX_IABP |
| 8 | `_HTX_CRRT` | 心脏移植手术+CRRT使用 | 术中或术后使用CRRT | D_IP_WDO_DIS_PAT_CNT_HTX_CRRT |
| 9 | `_HTX_MV48H` | 心脏移植手术+术后机械通气≤48小时 | 术后机械通气时间≤48小时 | D_IP_WDO_DIS_PAT_CNT_HTX_MV48H |
| 10 | `_HTX_COMP` | 心脏移植手术+术后并发症 | 术后发生手术相关并发症 | D_IP_WDO_DIS_PAT_CNT_HTX_COMP |
| 11 | `_HTX_SUR30D` | 心脏移植手术+术后30天存活 | 术后30天随访存活 | D_IP_IFW_VST_PAT_CNT_HTX_SUR30D |
| 12 | `_HTX_SUR1Y` | 心脏移植手术+术后1年存活 | 术后1年随访存活 | D_IP_IFW_VST_PAT_CNT_HTX_SUR1Y |
| 13 | `_HTX_SUR3Y` | 心脏移植手术+术后3年存活 | 术后3年随访存活 | D_IP_IFW_VST_PAT_CNT_HTX_SUR3Y |
| 14 | `_HTX_SUR5Y` | 心脏移植手术+术后5年存活 | 术后5年随访存活 | D_IP_IFW_VST_PAT_CNT_HTX_SUR5Y |
| 15 | `_HTX_SUR10Y` | 心脏移植手术+术后10年存活 | 术后10年随访存活 | D_IP_IFW_VST_PAT_CNT_HTX_SUR10Y |
| 16 | `_HTX_30D` | 心脏移植手术+术后满30天 | 术后满30天随访分母 | D_IP_IFW_SCH_PAT_CNT_HTX_30D |
| 17 | `_HTX_1Y` | 心脏移植手术+术后满1年 | 术后满1年随访分母 | D_IP_IFW_SCH_PAT_CNT_HTX_1Y |
| 18 | `_HTX_3Y` | 心脏移植手术+术后满3年 | 术后满3年随访分母 | D_IP_IFW_SCH_PAT_CNT_HTX_3Y |
| 19 | `_HTX_5Y` | 心脏移植手术+术后满5年 | 术后满5年随访分母 | D_IP_IFW_SCH_PAT_CNT_HTX_5Y |
| 20 | `_HTX_10Y` | 心脏移植手术+术后满10年 | 术后满10年随访分母 | D_IP_IFW_SCH_PAT_CNT_HTX_10Y |
| 21 | `_HTX_COMPL` | 心脏移植手术+数据完整度 | 上报数据完整度评分 | D_QC_NQI_RPT_PAT_IDX_HTX_COMPL |
| 22 | `_HTX_TIMELY` | 心脏移植手术+72小时内及时报送 | 72小时内及时报送数据 | D_QC_NQI_RPT_PAT_CNT_HTX_TIMELY |
| 23 | `_HTX_FU_COMPL` | 心脏移植手术+随访数据完整度 | 随访数据完整度评分 | D_QC_NQI_RPT_FUP_IDX_HTX_FU_COMPL |

---

## 建议处理

1. **`_HTX`** 为基础移植手术限定后缀，可考虑设计为通用器官移植系列（`_HTX` 心脏 / `_LTX` 肝脏 / `_PLTX` 肺脏 / `_RTX` 肾脏），支撑 4 个移植专业（#16-#19）共用。
2. 组合后缀（如 `_HTX_ECMO`）中 `_HTX` 为疾病/手术限定，`_ECMO` 等为治疗手段限定，建议 `_ECMO`/`_IABP`/`_CRRT` 作为通用治疗手段后缀单独入字典，`_HTX_ECMO` 为组合使用。
3. 存活率相关后缀（`_SUR30D`/`_SUR1Y` 等）建议设计为通用随访存活后缀，可被其他移植专业复用。
4. 时间窗口后缀（`_30D`/`_1Y`/`_3Y`/`_5Y`/`_10Y`）建议设计为通用随访时间窗口后缀，与 `_HTX` 组合使用（如 `_HTX_30D`），可被其他移植专业复用。
