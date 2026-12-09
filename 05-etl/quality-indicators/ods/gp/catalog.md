# Greenplum · 质量指标 ODS 作业清单

- 采集环境：`df-150`（机构 `531834332663808`）
- DF 主题：ODS定时同步（Topic ID `501702474240849920`）
- 目标数据源：`331555549422239744`（Greenplum，数据库 `HOSPITAL_HDW_GA2604`）
- 采集日期：2026-12-09；28 个 Job、13 个目标 schema。
- 来源：[原始 schema 清单](../../../../00-docs/references/quality-indicators/ods/schema清单.md) · [原始导出目录](../../../../00-docs/references/quality-indicators/ods/)；原始 Excel 按 Git Blob 原样归集。

此清单是环境采集事实，不是正式发版或部署验证结果；源 schema 不是厂商、产品或版本的证明，现场数据源由 Environment Profile 确定。所有 2026-12-09 Excel 的 Task 配置尚待解析、验证。

## 作业明细

| 目标 schema | 作业名称 | 作业 ID | 源 schema | 原生 Excel |
| --- | --- | --- | --- | --- |
| ods_blsj | [不良事件_batch](ods_blsj/不良事件_batch/) | 504337793159231490 | dbo | [不良事件_batch_20261209.xlsx](ods_blsj/不良事件_batch/不良事件_batch_20261209.xlsx) |
| ods_nms | [护理管理_batch](ods_nms/护理管理_batch/) | 504145743696590851 | dbo | [护理管理_batch_20261209.xlsx](ods_nms/护理管理_batch/护理管理_batch_20261209.xlsx) |
| ods_recis | [康复_batch](ods_recis/康复_batch/) | 501753528517097474 | dbo | [康复_batch_20261209210116.xlsx](ods_recis/康复_batch/康复_batch_20261209210116.xlsx) |
| ods_sf | [随访系统_batch](ods_sf/随访系统_batch/) | 509376869981714435 | cqwn_qysf | [随访系统_batch_20261209.xlsx](ods_sf/随访系统_batch/随访系统_batch_20261209.xlsx) |
| ods_vte | [VTE_batch](ods_vte/VTE_batch/) | 509380198581368834 | dbo | [VTE_batch_20261209.xlsx](ods_vte/VTE_batch/VTE_batch_20261209.xlsx) |
| ods_win60 | [winex_batch1](ods_win60/winex_batch1/) | 531113470091264 | WINDBA | [winex_batch1_20261209.xlsx](ods_win60/winex_batch1/winex_batch1_20261209.xlsx) |
| ods_win60 | [winex_batch2](ods_win60/winex_batch2/) | 533807200927744 | WINDBA | [winex_batch2_20261209.xlsx](ods_win60/winex_batch2/winex_batch2_20261209.xlsx) |
| ods_win60 | [winex_batch3](ods_win60/winex_batch3/) | 531340007747584 | WINDBA | [winex_batch3_20261209.xlsx](ods_win60/winex_batch3/winex_batch3_20261209.xlsx) |
| ods_win60 | [winex_batch4](ods_win60/winex_batch4/) | 531340207566848 | WINDBA | [winex_batch4_20261209.xlsx](ods_win60/winex_batch4/winex_batch4_20261209.xlsx) |
| ods_win60 | [winex_batch5](ods_win60/winex_batch5/) | 531340393971712 | WINDBA | [winex_batch5_20261209.xlsx](ods_win60/winex_batch5/winex_batch5_20261209.xlsx) |
| ods_win60 | [winex_batch6](ods_win60/winex_batch6/) | 531340582797312 | WINDBA | [winex_batch6_20261209.xlsx](ods_win60/winex_batch6/winex_batch6_20261209.xlsx) |
| ods_win60 | [winex_batch7](ods_win60/winex_batch7/) | 531340790792192 | WINDBA | [winex_batch7_20261209.xlsx](ods_win60/winex_batch7/winex_batch7_20261209.xlsx) |
| ods_win60 | [winex_batch8](ods_win60/winex_batch8/) | 531340974882816 | WINDBA | [winex_batch8_20261209.xlsx](ods_win60/winex_batch8/winex_batch8_20261209.xlsx) |
| ods_win60 | [winex_batch9](ods_win60/winex_batch9/) | 531341159596032 | WINDBA | [winex_batch9_20261209.xlsx](ods_win60/winex_batch9/winex_batch9_20261209.xlsx) |
| ods_win60 | [winex_batch10](ods_win60/winex_batch10/) | 531341413957632 | WINDBA | [winex_batch10_20261209.xlsx](ods_win60/winex_batch10/winex_batch10_20261209.xlsx) |
| ods_win60 | [winex_batch11](ods_win60/winex_batch11/) | 531341610852352 | WINDBA | [winex_batch11_20261209.xlsx](ods_win60/winex_batch11/winex_batch11_20261209.xlsx) |
| ods_win60 | [winex_batch12](ods_win60/winex_batch12/) | 531459419316224 | WINDBA | [winex_batch12_20261209.xlsx](ods_win60/winex_batch12/winex_batch12_20261209.xlsx) |
| ods_win60 | [winex_batch13](ods_win60/winex_batch13/) | 531749414055936 | WINDBA | [winex_batch13_20261209.xlsx](ods_win60/winex_batch13/winex_batch13_20261209.xlsx) |
| ods_wn_icu | [重症_batch](ods_wn_icu/重症_batch/) | 503929358949251074 | dbo | [重症_batch_20261209.xlsx](ods_wn_icu/重症_batch/重症_batch_20261209.xlsx) |
| ods_wn_lis | [检验_batch1](ods_wn_lis/检验_batch1/) | 503955682803808258 | dbo | [检验_batch1_20261209.xlsx](ods_wn_lis/检验_batch1/检验_batch1_20261209.xlsx) |
| ods_wn_lis | [检验_batch2](ods_wn_lis/检验_batch2/) | 510994127032121347 | dbo | [检验_batch2_20261209.xlsx](ods_wn_lis/检验_batch2/检验_batch2_20261209.xlsx) |
| ods_wn_ris | [winex_检查batch](ods_wn_ris/winex_检查batch/) | 531339789119488 | dbo | [winex_检查batch_20261209.xlsx](ods_wn_ris/winex_检查batch/winex_检查batch_20261209.xlsx) |
| ods_wn_ris | [检查_batch](ods_wn_ris/检查_batch/) | 501785291947735042 | dbo | [检查_batch_20261209.xlsx](ods_wn_ris/检查_batch/检查_batch_20261209.xlsx) |
| ods_wn_sm | [手麻_batch](ods_wn_sm/手麻_batch/) | 503922680275105794 | dbo | [手麻_batch_20261209.xlsx](ods_wn_sm/手麻_batch/手麻_batch_20261209.xlsx) |
| ods_yg | [院感_batch](ods_yg/院感_batch/) | 501702933802350594 | dbo | [院感_batch_20261209.xlsx](ods_yg/院感_batch/院感_batch_20261209.xlsx) |
| ods_ygjck | [院感基座库_batch](ods_ygjck/院感基座库_batch/) | 501733486052210691 | dbo | [院感基座库_batch_20261209.xlsx](ods_ygjck/院感基座库_batch/院感基座库_batch_20261209.xlsx) |
| ods_ys | [药事合理用药_batch](ods_ys/药事合理用药_batch/) | 512125490137364486 | dbo | [药事合理用药_batch_20261209.xlsx](ods_ys/药事合理用药_batch/药事合理用药_batch_20261209.xlsx) |
| ods_ys | [药事处方点评_batch](ods_ys/药事处方点评_batch/) | 512125490137364483 | dbo | [药事处方点评_batch_20261209.xlsx](ods_ys/药事处方点评_batch/药事处方点评_batch_20261209.xlsx) |

## 目标 schema 汇总

| 目标 schema | 作业数 |
| --- | ---: |
| [ods_blsj](ods_blsj/) | 1 |
| [ods_nms](ods_nms/) | 1 |
| [ods_recis](ods_recis/) | 1 |
| [ods_sf](ods_sf/) | 1 |
| [ods_vte](ods_vte/) | 1 |
| [ods_win60](ods_win60/) | 13 |
| [ods_wn_icu](ods_wn_icu/) | 1 |
| [ods_wn_lis](ods_wn_lis/) | 2 |
| [ods_wn_ris](ods_wn_ris/) | 2 |
| [ods_wn_sm](ods_wn_sm/) | 1 |
| [ods_yg](ods_yg/) | 1 |
| [ods_ygjck](ods_ygjck/) | 1 |
| [ods_ys](ods_ys/) | 2 |
| 合计 | 28 |

`康复_batch` 的 Job 头目标 schema 已在采集环境修正为 `ods_recis`（与 Task 级一致），以本次原始清单及导出文件为据。`winex_batch1` 的 2026-12-01 解析证据与本次导出分开标识，不能用旧依赖替代新配置的核实。
