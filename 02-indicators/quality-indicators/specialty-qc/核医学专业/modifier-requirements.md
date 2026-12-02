# 修饰词新建需求清单 — 核医学_26

> **批次**：核医学_26
> **标准版本**：V1.2.28
> **日期**：2026-05-10

---

## 需要新建的修饰词后缀

所有下列后缀均未在《业务域编码字典 V2.10》§七中找到匹配项，触发 `G1-字典缺失:修饰词`。

| # | 后缀代码 | 建议中文名 | 适用场景 | 触发指标编码示例 |
|---|---------|-----------|---------|----------------|
| 1 | `_BONE` | 全身骨显像 | 核医学全身骨显像检查筛选 | EXM_IEX_TST_PAT_CNT_BONE |
| 2 | `_EXTRAV` | 外渗 | 注射放射性药物发生外渗 | EXM_IEX_TST_PAT_CNT_BONE_EXTRAV |
| 3 | `_DTC` | 分化型甲状腺癌 | 分化型甲状腺癌（乳头状/滤泡状）诊断限定 | IP_WDO_DIS_PAT_CNT_DTC_I131 |
| 4 | `_I131` | 131I治疗 | 131I放射性碘治疗限定 | IP_WDO_DIS_PAT_CNT_DTC_I131 |
| 5 | `_TSHOK` | TSH达标 | 131I治疗前TSH＞30mIU/L | IP_WDO_DIS_PAT_CNT_DTC_I131_TSHOK |
| 6 | `_NM` | 核医学实验室 | 核医学实验室科室限定 | LAB_SPT_ORD_ITM_CNT_NM_EQA |
| 7 | `_EQA` | 室间质评可参评 | 已开展且已组织室间质评的项目 | LAB_SPT_ORD_ITM_CNT_NM_EQA |
| 8 | `_EQAPART` | 参加室间质评 | 实际参加室间质评的项目 | LAB_SPT_ORD_ITM_CNT_NM_EQAPART |
| 9 | `_SPECT` | SPECT | SPECT（单光子发射断层显像）检查类型 | EXM_IEX_AUD_RPTD_CNT_SPECT |
| 10 | `_IMGOK` | 图像质量合格 | 图像质量评价合格 | EXM_IEX_AUD_RPTD_CNT_SPECT_IMGOK |
| 11 | `_PETCT` | PET/CT | PET/CT（正电子发射断层/计算机断层成像）检查类型 | EXM_IEX_AUD_RPTD_CNT_PETCT |
| 12 | `_FDG` | 18F-FDG | 18F-FDG示踪剂限定 | EXM_IEX_RPT_RPTD_CNT_PETCT_FDG_LYM |
| 13 | `_LYM` | 淋巴瘤 | 淋巴瘤诊断限定 | EXM_IEX_RPT_RPTD_CNT_PETCT_FDG_LYM |
| 14 | `_DVL` | 多维尔评分 | Deauville评分完成 | EXM_IEX_RPT_RPTD_CNT_PETCT_FDG_LYM_DVL |
| 15 | `_RPTCOMP` | 报告要素完整 | PET/CT报告要素书写完整 | EXM_IEX_RPT_RPTD_CNT_PETCT_RPTCOMP |
| 16 | `_IP` | 住院 | 住院患者限定（已有 `_ICU` 先例） | EXM_IEX_RPT_RPTD_CNT_PETCT_FDG_IP_1ST_PATH |
| 17 | `_1ST` | 首次 | 本院首次检查 | EXM_IEX_RPT_RPTD_CNT_PETCT_FDG_IP_1ST_PATH |
| 18 | `_PATH` | 有病理结果 | 有对应病理检查结果 | EXM_IEX_RPT_RPTD_CNT_PETCT_FDG_IP_1ST_PATH |
| 19 | `_DXMATCH` | 诊断符合 | 检查报告结论与病理结果符合 | EXM_IEX_RPT_RPTD_CNT_PETCT_FDG_IP_1ST_PATH_DXMATCH |

---

**共计 19 条新建需求**，建议纳入《业务域编码字典》§七 下一版本扩展评审。
