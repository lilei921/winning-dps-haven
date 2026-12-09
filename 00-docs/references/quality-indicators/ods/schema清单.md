# ODS定时同步作业 Schema 清单

- 环境：df-150（机构 531834332663808）
- 主题：ODS定时同步（topicId `501702474240849920`）
- 目标数据源：`331555549422239744`（HDW Greenplum，库 `HOSPITAL_HDW_GA2604`）
- 查询时间：2026-12-09
- 作业数：28

## 明细

| 作业名 | 作业 ID | 源 schema | 目标 schema |
|---|---|---|---|
| VTE_batch | 509380198581368834 | dbo | ods_vte |
| winex_batch1 | 531113470091264 | WINDBA | ods_win60 |
| winex_batch2 | 533807200927744 | WINDBA | ods_win60 |
| winex_batch3 | 531340007747584 | WINDBA | ods_win60 |
| winex_batch4 | 531340207566848 | WINDBA | ods_win60 |
| winex_batch5 | 531340393971712 | WINDBA | ods_win60 |
| winex_batch6 | 531340582797312 | WINDBA | ods_win60 |
| winex_batch7 | 531340790792192 | WINDBA | ods_win60 |
| winex_batch8 | 531340974882816 | WINDBA | ods_win60 |
| winex_batch9 | 531341159596032 | WINDBA | ods_win60 |
| winex_batch10 | 531341413957632 | WINDBA | ods_win60 |
| winex_batch11 | 531341610852352 | WINDBA | ods_win60 |
| winex_batch12 | 531459419316224 | WINDBA | ods_win60 |
| winex_batch13 | 531749414055936 | WINDBA | ods_win60 |
| winex_检查batch | 531339789119488 | dbo | ods_wn_ris |
| 不良事件_batch | 504337793159231490 | dbo | ods_blsj |
| 康复_batch | 501753528517097474 | dbo | ods_recis |
| 手麻_batch | 503922680275105794 | dbo | ods_wn_sm |
| 护理管理_batch | 504145743696590851 | dbo | ods_nms |
| 检查_batch | 501785291947735042 | dbo | ods_wn_ris |
| 检验_batch1 | 503955682803808258 | dbo | ods_wn_lis |
| 检验_batch2 | 510994127032121347 | dbo | ods_wn_lis |
| 药事合理用药_batch | 512125490137364486 | dbo | ods_ys |
| 药事处方点评_batch | 512125490137364483 | dbo | ods_ys |
| 重症_batch | 503929358949251074 | dbo | ods_wn_icu |
| 院感_batch | 501702933802350594 | dbo | ods_yg |
| 院感基座库_batch | 501733486052210691 | dbo | ods_ygjck |
| 随访系统_batch | 509376869981714435 | cqwn_qysf | ods_sf |

## 按目标 schema 汇总

| 目标 schema | 作业数 | 作业 |
|---|---|---|
| ods_win60 | 13 | winex_batch1 ~ winex_batch13 |
| ods_recis | 1 | 康复_batch |
| ods_wn_ris | 2 | winex_检查batch、检查_batch |
| ods_wn_lis | 2 | 检验_batch1、检验_batch2 |
| ods_ys | 2 | 药事合理用药_batch、药事处方点评_batch |
| ods_vte | 1 | VTE_batch |
| ods_blsj | 1 | 不良事件_batch |
| ods_wn_sm | 1 | 手麻_batch |
| ods_nms | 1 | 护理管理_batch |
| ods_wn_icu | 1 | 重症_batch |
| ods_yg | 1 | 院感_batch |
| ods_ygjck | 1 | 院感基座库_batch |
| ods_sf | 1 | 随访系统_batch |

> 2026-12-09：`康复_batch` 作业头目标 schema 已由 `ods` 更正为 `ods_recis`（与任务级一致），导出快照同步更新。
