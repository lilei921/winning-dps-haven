# 修饰词新建需求清单

> 批次号: 药事管理_31
> 生成时间: 2026-05-10
> 来源专业: 药事管理
> 未命中修饰词总数: 29 个（本轮修订后减少 _EM_DONE/_EM(OPX域)、_DRUG_DONE/_DRUG(IPX域) 4个，实际需新建约25个）

---

## 1. 需新建的修饰词后缀

| 序号 | 后缀代码（建议） | 含义（建议中文名） | 后缀分类 | 来源发文指标 | 引用指标编码 | 引用次数 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | _PHY | 注册医师 | 人员类型限定 | 医师人数与药师人数之比 | HR_HCM_MGT_DOC_S_DCNT_PHY | 1 |
| 2 | _PHM | 药师 | 人员类型限定 | 医师人数与药师人数之比 | HR_HCM_MGT_DOC_S_DCNT_PHM | 1 |
| 3 | _CPHM | 临床药师 | 人员类型限定 | 每百张床位临床药师人数 | HR_HCM_MGT_DOC_S_DCNT_CPHM | 1 |
| 4 | _DRUG | 用药/药品处方 | 业务类型限定 | 住院患者用药医嘱审核率 / 门急诊处方审核率 / 跨域SUM | IP_WDT_ORD_ITM_CNT_DRUG / OP_FUL_ORD_RPTD_CNT_DRUG / EM_IHR_ORD_RPTD_CNT_DRUG / OP_FUL_ORD_PAT_CNT_DRUG / EM_IHR_VST_PAT_CNT_DRUG / IP_WDO_DIS_PAT_CNT_DRUG | 6 |
| 5 | _OP | 门诊（OPX域） | 渠道限定 | 门诊处方审核率 | PHM_OPX_AUD_ITM_CNT_OP | 1 |
| 6 | _OP | 门诊（PDM域） | 渠道限定 | 门诊处方点评率 | PHM_PDM_AUD_ITM_CNT_OP | 3 |
| 7 | _EM | 急诊（PDM域） | 渠道限定 | 急诊处方点评率 | PHM_PDM_AUD_ITM_CNT_EM | 3 |
| 8 | _RV | 已点评 | 质量限定 | 住院患者用药医嘱点评率 | IP_WDO_DIS_PAT_CNT_RV | 2 |
| 9 | _RV_OK | 已点评合理 | 复合限定 | 住院患者用药医嘱合理率 | IP_WDO_DIS_PAT_CNT_RV_OK | 1 |
| 10 | _KD | 重点监控药品 | 药品类型限定 | 重点监控合理用药药品住院患者用药医嘱点评率 | IP_WDO_DIS_PAT_CNT_KD | 2 |
| 11 | _KD_RV | 重点监控药品已点评 | 复合限定 | 重点监控合理用药药品住院患者用药医嘱点评率 | IP_WDO_DIS_PAT_CNT_KD_RV | 2 |
| 12 | _KD_RV_OK | 重点监控药品已点评合理 | 复合限定 | 重点监控合理用药药品住院患者用药医嘱合理率 | IP_WDO_DIS_PAT_CNT_KD_RV_OK | 1 |
| 13 | _OP_OK | 门诊合理 | 复合限定 | 门诊处方合理率 | PHM_PDM_AUD_ITM_CNT_OP_OK | 1 |
| 14 | _EM_OK | 急诊合理 | 复合限定 | 急诊处方合理率 | PHM_PDM_AUD_ITM_CNT_EM_OK | 1 |
| 15 | _MAE_ERR | 药品不良反应用药错误 | 事件类型限定（QC_AEM域） | 用药错误报告率 | QC_AEM_RPT_ENC_CNT_MAE_ERR | 1 |
| 16 | _MAE_SN | 药品不良反应严重或新的 | 质量限定（QC_AEM域） | 严重或新的药品不良反应上报比例 | QC_AEM_RPT_ENC_CNT_MAE_SN | 1 |
| 17 | _PHMCARE | 药学监护 | 业务类型限定 | 住院患者药学监护率 | IP_WDO_DIS_PAT_CNT_PHMCARE | 1 |
| 18 | _IVF | 静脉输液 | 用药方式限定 | 住院患者静脉输液使用率等 | IP_WDO_DIS_PAT_CNT_IVF / PHM_IPX_USE_DRUG_VOL_IVF / PHM_IPX_USE_DRUG_DCNT_IVF / IP_WDT_MON_BED_DAY_IVF | 5 |
| 19 | _IVPUMP | 静脉输液泵 | 用药方式限定 | 住院患者静脉输液泵使用率 | IP_WDO_DIS_PAT_CNT_IVPUMP | 1 |
| 20 | _AB | 抗菌药物 | 药品类型限定 | 住院患者抗菌药物使用率/使用强度 | IP_WDO_DIS_PAT_CNT_AB / PHM_IPX_USE_DRUG_DDD_AB | 2 |
| 21 | _SAB | 特殊使用级抗菌药物 | 药品类型限定 | 住院患者特殊使用级抗菌药物使用强度 | PHM_IPX_USE_DRUG_DDD_SAB | 1 |
| 22 | _C1 | Ⅰ类切口 | 手术限定 | Ⅰ类切口手术抗菌药物时长≤24h比例 | SUR_IOP_OPR_PAT_CNT_C1 | 2 |
| 23 | _C2 | Ⅱ类切口 | 手术限定 | Ⅱ类切口手术抗菌药物时长≤24h比例 | SUR_IOP_OPR_PAT_CNT_C2 | 2 |
| 24 | _C1_IVAB24 / _C2_IVAB24 | Ⅰ/Ⅱ类切口静脉抗菌药≤24h | 复合限定 | Ⅰ/Ⅱ类切口手术抗菌药物时长≤24h比例 | SUR_IOP_OPR_PAT_CNT_C1_IVAB24 / _C2_IVAB24 | 2 |
| 25 | _EMG | 急诊（OPX域） | 渠道限定 | 急诊处方审核率 | PHM_OPX_AUD_ITM_CNT_EMG | 1 |
| 26 | _MAE | 药品不良反应（QC_AEM域） | 事件分类限定 | 严重或新的药品不良反应上报比例等 | QC_AEM_RPT_ENC_CNT_MAE | 3 |

## 2. 待确认事项

- `_RV`（已点评）为新增后缀，用于 IP_WDO_DIS_PAT_CNT 的住院点评结果派生
- `_KD_RV` / `_KD_RV_OK` 为复合后缀：重点监控药品 + 已点评 (+ 合理)
- `_OP` / `_EM` 可能具有高频跨域复用价值，建议纳入§7.2业务限定作为通用渠道后缀
- `_MAE_ERR`（药品不良反应+用药错误）为复合后缀，归入QC_AEM域管理（V5.16迁移后）
- `_MAE_SN`（药品不良反应+严重或新的）归入QC_AEM域（V5.16迁移后）
- `_MAE`（药品不良反应）为QC_AEM域事件分类限定后缀，V5.16已定义但需确认是否已在修饰词字典
- `_AB`（抗菌药物）为高频复用后缀（引用2次），建议优先纳入字典§7.2
- `_IVF`（静脉输液）为最高频复用后缀（引用4次），建议优先纳入字典§7.2
- `_DRUG`（用药）用于跨域SUM加数行（OP/EM/IP各域用药患者人次）；IPX域已将用药医嘱条目数提升为原子，不再使用_DRUG后缀
- `_EM_DONE`（急诊已完成审核）已随EPX场景独立而拆解为EPX域_DONE，不再作为OPX域后缀
- `_EM`（急诊）在OPX域已取消（急诊提升为EPX独立原子），但PDM域仍使用_EM_RV等复合后缀
- `_C1_IVAB24` / `_C2_IVAB24` 属于多级复合后缀，建议确认是否允许超过2级组合
