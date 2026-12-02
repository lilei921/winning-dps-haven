# 修饰词新建需求清单 — 感染性疾病_09

> **标准版本**：V1.2.19  
> **批次**：感染性疾病_09  
> **生成日期**：2026-04-28  

以下修饰词后缀在《业务域编码字典 V2.8》§七中不存在，需提交字典管理委员会评审后新增。

| # | 后缀代码 | 后缀含义 | 所属分类 | 来源指标编码示例 | 说明 |
|---|---------|---------|---------|----------------|------|
| 1 | `_FLU` | 流感 | 疾病限定 | IP_WDO_DIS_PAT_CNT_FLU | 筛选诊断为流感（ICD-10 J09-J11）的患者 |
| 2 | `_AVDRUG` | 抗流感病毒药物 | 药物限定 | IP_WDO_DIS_PAT_CNT_FLU_AVDRUG | 筛选使用抗流感病毒药物的患者；药物包括奥司他韦、扎那米韦、帕拉米韦、玛巴洛沙韦、阿比多尔等 |
| 3 | `_PATHPOS` | 病原学阳性 | 检验结果限定 | IP_WDO_DIS_PAT_CNT_FLU_AVDRUG_PATHPOS | 筛选病原学诊断结果为阳性的患者 |
| 4 | `_ABX` | 抗菌药物 | 药物限定 | OP_FUL_VST_PAT_CNT_FLU_ABX | 筛选使用抗菌药物（全身给药）的患者；已在V5降级清单中使用 |
| 5 | `_SEV` | 重症 | 严重程度限定 | IP_WDO_DIS_PAT_CNT_FLU_SEV | 筛选符合重症/危重症诊断标准的患者；已在V5降级清单中使用 |
| 6 | `_DEATH` | 死亡 | 结局限定 | IP_WDO_DIS_PAT_CNT_FLU_SEV_DEATH | 筛选出院方式为死亡的患者；已在V5降级清单中使用 |
| 7 | `_DIARR` | 感染性腹泻 | 疾病限定 | IP_WDO_DIS_PAT_CNT_DIARR | 筛选诊断为感染性腹泻（ICD-10 A00-A09）的患者 |
| 8 | `_FLUID` | 补液治疗 | 治疗限定 | IP_WDO_DIS_PAT_CNT_DIARR_FLUID | 筛选接受补液治疗（口服/静脉）的患者 |
| 9 | `_ORS` | 口服补液盐 | 药物限定 | IP_WDO_DIS_PAT_CNT_DIARR_FLUID_ORS | 筛选使用口服补液盐（ORS）治疗的患者 |
| 10 | `_HCV_AB` | HCV抗体阳性 | 检验结果限定 | IP_WDO_DIS_PAT_CNT_HCV_AB | 筛选首次检出HCV抗体阳性的患者 |
| 11 | `_HCVRNA` | HCV-RNA检测 | 检验行为限定 | IP_WDO_DIS_PAT_CNT_HCV_AB_HCVRNA | 筛选行HCV-RNA检测（定性/定量）的患者 |
| 12 | `_HCVRNA_POS` | HCV-RNA阳性 | 检验结果限定 | IP_WDO_DIS_PAT_CNT_HCVRNA_POS | 筛选HCV-RNA检测结果为阳性的患者 |
| 13 | `_AVT` | 抗病毒治疗 | 治疗限定 | IP_WDO_DIS_PAT_CNT_HCVRNA_POS_AVT | 筛选行抗病毒治疗的HCV患者 |
| 14 | `_BBE` | 血源性职业暴露 | 事件限定 | INF_ICS_MON_NUR_DCNT_BBE | 筛选发生血源性职业暴露的护士 |

**备注**：
- 后缀 `_ABX`、`_SEV`、`_DEATH` 已在《原子指标清单V5》降级清单中广泛使用，建议优先纳入字典 §七；
- 疾病限定后缀（`_FLU`、`_DIARR`）为感染性疾病专业特有，建议以疾病编码族为命名依据。
