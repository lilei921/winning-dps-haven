# 修饰词新建需求清单

> **来源政策**：医疗质量安全核心制度落实情况监测指标（2025年版）
> **解析批次**：核心制度_33
> **生成时间**：2026-05-13

---

## 需新建的修饰词后缀

| # | 后缀代码 | 含义 | 适用域 | 触发指标编码 | 说明 |
| --- | --- | --- | --- | --- | --- |
| 1 | `_48H` | 48小时内 | IP | IP_WDT_TNO_PAT_CNT_48H | 入院后48小时内发生的事件 |
| 2 | `_8H` | 8小时内 | IP | IP_WDT_ORD_PAT_CNT_8H | 入院后8小时内发生的事件 |
| 3 | `_NORM` | 规范完整 | IP/QC | IP_WDR_VST_PAT_CNT_NORM | 记录规范完整性达标 |
| 4 | `_UNPLAN` | 非计划 | SUR/IP | SUR_IOP_OPR_PAT_CNT_UNPLAN | 非择期/非计划类事件 |
| 5 | `_ECSL` | 急会诊 | IP | IP_WDR_CSL_PAT_CNT_ECSL | Emergency Consultation，急会诊类型筛选，避免与OP域_EMG（急诊渠道）冲突 |
| 6 | `_ECSL10M` | 急会诊10分钟内 | IP | IP_WDR_CSL_PAT_CNT_ECSL10M | 急会诊+10分钟内到位复合条件 |
| 7 | `_ECSL_EFF` | 急会诊有效 | IP | IP_WDR_CSL_PAT_CNT_ECSL_EFF | 急会诊后开具医嘱 |
| 8 | `_GEN` | 普通会诊 | IP | IP_WDR_CSL_PAT_CNT_GEN | 普通会诊类型筛选 |
| 9 | `_GEN24H` | 普通会诊24小时内 | IP | IP_WDR_CSL_PAT_CNT_GEN24H | 普通会诊+24小时内完成 |
| 10 | `_GEN_EFF` | 普通会诊有效 | IP | IP_WDR_CSL_PAT_CNT_GEN_EFF | 普通会诊后开具医嘱 |
| 11 | `_SUR_NL1` | 手术患者特级一级护理 | IP | IP_WDO_DIS_PAT_CNT_SUR_NL1 | 手术患者出院时护理级别为特级/一级 |
| 12 | `_SUR4_HO` | 四级手术当日交接班 | IP | IP_WDT_RCD_PAT_CNT_SUR4_HO | 四级手术当日完成床旁交接班 |
| 13 | `_LV4` | 四级手术 | SUR | SUR_IOP_OPR_PAT_CNT_LV4 | 手术分级=四级 |
| 14 | `_LV3` | 三级手术 | SUR | SUR_IOP_OPR_PAT_CNT_LV3 | 手术分级=三级 |
| 15 | `_LV34` | 三四级手术 | SUR | SUR_IOP_OPR_SURG_DCNT_LV34 | 手术分级=三级或四级 |
| 16 | `_REPLAN` | 非计划再次住院手术 | IP/QC | IP_WDI_ADM_PAT_CNT_REPLAN | 非计划再次住院或再次手术 |
| 17 | `_REPLAN_DIFF` | 非计划再次住院手术疑难讨论 | QC | QC_NQI_MON_PAT_CNT_REPLAN_DIFF | 非计划再次住院/手术+完成疑难讨论 |
| 18 | `_REPLAN_DIFFREC` | 非计划再次住院手术疑难讨论记录完整 | QC | QC_NQI_MON_PAT_CNT_REPLAN_DIFFREC | 疑难讨论+结论记入病历 |
| 19 | `_HICOST` | 高额异常费用 | IP/QC | IP_WDO_DIS_PAT_CNT_HICOST | 住院费用≥20万元 |
| 20 | `_HICOST_DIFF` | 高额费用疑难讨论 | QC | QC_NQI_MON_PAT_CNT_HICOST_DIFF | 高额费用+完成疑难讨论 |
| 21 | `_SUCC` | 抢救成功 | EM | EM_IHR_RSC_PAT_CNT_SUCC | 抢救后存活>24h |
| 22 | `_DISC` | 术前讨论完成 | SUR | SUR_SAP_ORD_PAT_CNT_DISC | 术前讨论已完成 |
| 23 | `_DISC_SRGN` | 术前讨论术者参加 | SUR | SUR_SAP_ORD_PAT_CNT_DISC_SRGN | 术前讨论+术者参加 |
| 24 | `_PLAN` | 计划一致 | SUR | SUR_IOP_OPR_PAT_CNT_PLAN | 实际手术与术前计划一致 |
| 25 | `_SRGN` | 术者一致 | SUR | SUR_IOP_OPR_PAT_CNT_SRGN | 实际术者与计划术者一致 |
| 26 | `_DTH5D` | 死亡5日内讨论完成 | QC | QC_NQI_MON_PAT_CNT_DTH5D | 死亡5个工作日内完成讨论 |
| 27 | `_DTH_ADMIN` | 医务部门组织死亡讨论 | QC | QC_NQI_MON_PAT_CNT_DTH_ADMIN | 医务部门组织的死亡讨论 |
| 28 | `_DISP` | 医疗纠纷 | IP | IP_WDO_DTH_PAT_CNT_DISP | 发生医疗纠纷 |
| 29 | `_DTH_CHIEF` | 科主任主持死亡讨论 | QC | QC_NQI_MON_PAT_CNT_DTH_CHIEF | 科主任主持的死亡讨论 |
| 30 | `_DTH` | 死亡患者 | MR | MR_MRA_RPT_RPTD_CNT_DTH | 死亡患者相关 |
| 31 | `_DTH_REQ` | 应上传死亡病案 | MR | MR_MRA_RPT_RPTD_CNT_DTH_REQ | HQMS要求上传的死亡病案 |
| 32 | `_D0` | 当日终止 | IP | IP_WDT_STP_ITM_CNT_D0 | 开具当日即终止 |
| 33 | `_LONG` | 长期医嘱 | IP | IP_WDT_ORD_ITM_CNT_LONG | 长期医嘱类型 |
| 34 | `_OVERLAP` | 时间重合 | SUR | SUR_IOP_OPR_PAT_CNT_OVERLAP | 同一医师手术时间重合 |
| 35 | `_LV4_MDT` | 四级手术MDT完成 | SUR | SUR_SAP_ORD_PAT_CNT_LV4_MDT | 四级手术+术前MDT完成 |
| 36 | `_LV34_REG` | 三四级手术备案术种 | SUR | SUR_SAP_ORD_SURG_DCNT_LV34_REG | 备案的三四级手术术种 |
| 37 | `_ABXSP` | 特殊级抗菌药物 | PHM | PHM_PDM_AUD_ITM_CNT_ABXSP | 特殊使用级抗菌药物 |
| 38 | `_ABXSP_CSL` | 特殊级抗菌药物有会诊 | PHM | PHM_PDM_AUD_ITM_CNT_ABXSP_CSL | 特殊级+有对应会诊记录 |
| 39 | `_EVAL` | 输血后评估记录 | TRN | TRN_BTU_TRT_PAT_CNT_EVAL | 输血后评估记录规范 |
| 40 | `_AUTO` | 自体血回输 | TRN | TRN_BTU_TRT_PAT_CNT_AUTO | 使用自体血回输 |
| 41 | `_IOP` | 术中输血 | TRN | TRN_BTU_TRT_PAT_CNT_IOP | 术中进行输血 |
| 42 | `_IP` | 住院（危急值） | QC | QC_NQI_CRV_RPTD_CNT_IP | 住院患者危急值 |
| 43 | `_IP_D0` | 住院危急值当日处置 | QC | QC_NQI_CRV_RPTD_CNT_IP_D0 | 住院危急值+当日处置 |

---

## 建议处理方式

1. **高频复用类**（建议优先纳入字典）：`_LV4`、`_LV3`、`_LV34`、`_UNPLAN`、`_SUCC`、`_LONG`、`_OVERLAP`
2. **核心制度专用类**（可暂缓，待其他政策需求验证复用性）：`_48H`、`_8H`、`_NORM`、`_DISC`、`_DTH5D`等
3. **组合修饰类**（建议拆分或保持单一后缀，由TAG表达组合语义）：`_ECSL10M`、`_GEN24H`、`_ABXSP_CSL`等

---

## 注意事项

- `_ECSL`（Emergency Consultation）为新增后缀，用于IP域急会诊场景，避免与OP域 `_EMG`（急诊渠道）语义冲突
- `_LV4`/`_LV3` 可考虑参数化为 `_LV{n}` 模式，减少字典膨胀
- 所有新增后缀需经指标管理委员会评审后方可正式纳入《业务域编码字典》§七
