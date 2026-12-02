# 修饰词新建需求清单 — 疼痛专业_13

> **标准版本**：V1.2.20  
> **批次**：疼痛专业_13  
> **生成日期**：2026-04-29  

以下修饰词后缀在《业务域编码字典 V2.8》§七中不存在，需提交字典管理委员会评审后新增。

| # | 后缀代码 | 后缀含义 | 所属分类 | 来源指标编码示例 | 说明 |
|---|---------|---------|---------|----------------|------|
| 1 | `_MD` | 执业医师 | 人员类别限定 | HR_HCM_MGT_DOC_DCNT_MD | 筛选在册执业医师；已在V5降级清单使用 |
| 2 | `_PAINEVAL` | 疼痛评估 | 评估行为限定 | IP_WDO_DIS_PAT_CNT_PAINEVAL_8H | 筛选完成疼痛程度评估（VAS/NRS/VRS/FPS-R等）的患者 |
| 3 | `_8H` | 8小时内 | 时间窗口限定 | IP_WDO_DIS_PAT_CNT_PAINEVAL_8H | 筛选入院8小时内完成特定操作的患者 |
| 4 | `_PHN` | 带状疱疹后神经痛 | 疾病限定 | IP_WDO_DIS_PAT_CNT_PHN | 筛选诊断为带状疱疹后神经痛（ICD-10 B02.2）的患者 |
| 5 | `_1LDRUG` | 一线药物 | 药物分类限定 | IP_WDO_DIS_PAT_CNT_PHN_FIRST_1LDRUG | 筛选使用一线治疗药物的患者；药物包括钙离子通道调节剂、钠离子通道阻断剂、抗抑郁药等 |
| 6 | `_TRT` | 治疗 | 治疗限定 | IP_WDO_DIS_PAT_CNT_PHN_TRT | 筛选接受治疗的患者；TRT为活动码但此处作为修饰词限定"经治疗"群体 |
| 7 | `_EFF` | 有效缓解 | 结局限定 | IP_WDO_DIS_PAT_CNT_PHN_TRT_EFF | 筛选治疗后有效缓解的患者 |
| 8 | `_SURG` | 手术 | 手术限定 | IP_WDO_DIS_PAT_CNT_PHN_SURG | 筛选行手术治疗的患者；手术范围包括颅和周围神经破坏术（04.2x）、神经刺激器/输注泵置入等 |
| 9 | `_COMP` | 并发症 | 事件限定 | IP_WDO_DIS_PAT_CNT_PHN_SURG_COMP | 筛选发生手术并发症的患者；已在V5降级清单使用 |
| 10 | `_MENTALEVAL` | 精神心理评估 | 评估行为限定 | IP_WDO_DIS_PAT_CNT_PHN_MENTALEVAL | 筛选完成精神心理评估（GAD-7/PHQ-9等量表）的患者 |
| 11 | `_CANPAIN` | 癌症疼痛 | 疾病限定 | IP_WDO_DIS_PAT_CNT_CANPAIN | 筛选诊断为癌症疼痛（ICD-10 R52.1/R52.2/R52.9）的患者 |
| 12 | `_FULLEVAL` | 全面评估 | 评估行为限定 | IP_WDO_DIS_PAT_CNT_CANPAIN_FULLEVAL_24H | 筛选完成疼痛全面评估（BPI等方法）的患者 |
| 13 | `_24H` | 24小时内 | 时间窗口限定 | IP_WDO_DIS_PAT_CNT_CANPAIN_FULLEVAL_24H | 筛选入院24小时内完成特定操作的患者 |
| 14 | `_MODSEV` | 中重度 | 严重程度限定 | IP_WDO_DIS_PAT_CNT_CANPAIN_MODSEV | 筛选中重度疼痛患者（VAS/NRS≥4分） |
| 15 | `_OPIOID` | 阿片类药物 | 药物分类限定 | IP_WDO_DIS_PAT_CNT_CANPAIN_MODSEV_OPIOID | 筛选使用阿片类药物治疗的患者 |
| 16 | `_DEATH` | 死亡 | 结局限定 | IP_WDO_DIS_PAT_CNT_CANPAIN_SURG_DEATH | 筛选出院方式为死亡的患者；已在V5降级清单使用 |
| 17 | `_7D` | 7天 | 时间窗口限定 | IP_IFW_VST_PAT_CNT_CANPAIN_MODSEV_7D | 筛选出院后7天内完成随访的患者 |

**备注**：
- 后缀 `_MD`、`_COMP`、`_DEATH` 已在《原子指标清单V5》降级清单中广泛使用，建议优先纳入字典 §七；
- 疾病限定后缀（`_PHN`、`_CANPAIN`）为疼痛专业特有，建议以疾病编码族为命名依据；
- 时间窗口后缀（`_8H`、`_24H`、`_7D`）建议统一为 `_<数字><单位>` 格式，与已有 `_L7D`（近7日）、`_L30D`（近30日）形成系列。
