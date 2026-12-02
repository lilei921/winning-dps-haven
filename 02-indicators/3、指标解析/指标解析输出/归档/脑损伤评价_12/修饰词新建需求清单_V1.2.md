# 修饰词新建需求清单

> 来源：脑损伤评价（12_脑损伤评价医疗质量控制指标 2024年版）

| 后缀编码 | 后缀名称 | 引用指标编码 | 建议归类 |
| --- | --- | --- | --- |
| `_ICH` | 自发性脑出血 | `D_IP_WDO_DIS_PAT_CNT_ICH` | 业务限定 |
| `_ICH_CTA` | 自发性脑出血+CTA检查 | `D_IP_WDO_DIS_PAT_CNT_ICH_CTA` | 业务限定 |
| `_ICH_GCS` | 自发性脑出血+GCS评估 | `D_IP_WDO_DIS_PAT_CNT_ICH_GCS` | 业务限定 |
| `_ICH_MRS` | 自发性脑出血+mRS评估 | `D_IP_WDO_DIS_PAT_CNT_ICH_MRS` | 业务限定 |
| `_ICH_MOD_BP` | 轻中度自发性脑出血+紧急降压治疗 | `D_IP_WDO_DIS_PAT_CNT_ICH_MOD_BP` | 业务限定 |
| `_ICH_MOD_BPE` | 轻中度自发性脑出血+紧急降压有效 | `D_IP_WDO_DIS_PAT_CNT_ICH_MOD_BPE` | 业务限定 |
| `_ICH_FUP` | 自发性脑出血+6个月随访完成 | `D_IP_WDO_DIS_PAT_CNT_ICH_FUP` | 业务限定 |
| `_TBI_SEV` | 急性重型颅脑创伤 | `D_IP_WDO_DIS_PAT_CNT_TBI_SEV` | 业务限定 |
| `_TBI_SEV_ICP` | 急性重型颅脑创伤+ICP监测 | `D_IP_WDO_DIS_PAT_CNT_TBI_SEV_ICP` | 业务限定 |
| `_TBI` | 急性颅脑创伤 | `D_IP_WDO_DIS_PAT_CNT_TBI` | 业务限定 |
| `_TBI_GCS` | 急性颅脑创伤+GCS评估 | `D_IP_WDO_DIS_PAT_CNT_TBI_GCS` | 业务限定 |
| `_TBI_FUP_GOS` | 急性颅脑创伤+6个月随访GOS评估 | `D_IP_WDO_DIS_PAT_CNT_TBI_FUP_GOS` | 业务限定 |
| `_AIS_FIRST` | 急性脑梗死+初诊 | `D_IP_WDO_DIS_PAT_CNT_AIS_FIRST` | 业务限定 |
| `_AIS_FIRST_CVA` | 急性脑梗死+初诊+脑血管影像学评估 | `D_IP_WDO_DIS_PAT_CNT_AIS_FIRST_CVA` | 业务限定 |
| `_CI` | 脑梗死 | `D_IP_WDO_DIS_PAT_CNT_CI` | 业务限定 |
| `_CI_REHAB` | 脑梗死+康复治疗 | `D_IP_WDO_DIS_PAT_CNT_CI_REHAB` | 业务限定 |

共 16 条新建需求。

**备注**：
- `_FIRST`（初诊）已存在于业务域编码字典 §7.2，但组合后缀 `_AIS_FIRST` 整体为新建
- 疾病类修饰词（`_ICH`/`_TBI`/`_AIS`/`_CI`）建议参照已有 `_STROKE`（脑卒中）的归类方式纳入字典
