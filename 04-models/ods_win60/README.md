# ODS · ods_win60 · 表模型

Greenplum / ods_win60，WiNEX 原始同步层，与 HDW、ODR 平级维护。与 HDW 共用数据库不代表模型归属 HDW。按 schema 单独组织，不按 Job 复制。

来源：[winex_batch1](../../05-etl/quality-indicators/ods/gp/ods_win60/winex_batch1/winex_batch1_20261201.json)。共 15 张表、926 个已观察字段。均为 DF 作业快照，待核实。

| 表 | 字段数 | 导出表说明 |
| --- | ---: | --- |
| [appointment](appointment.md) | 52 | 未导出 |
| [chart_item_value](chart_item_value.md) | 49 | 未导出 |
| [chart_main](chart_main.md) | 92 | 未导出 |
| [clibasic_surg_enc_info](clibasic_surg_enc_info.md) | 50 | 未导出 |
| [clibasic_surgery](clibasic_surgery.md) | 42 | 未导出 |
| [clinical_order](clinical_order.md) | 103 | 未导出 |
| [clinical_order_item](clinical_order_item.md) | 65 | 未导出 |
| [cycle_emergency_rescue_status](cycle_emergency_rescue_status.md) | 37 | 未导出 |
| [diagnosis_encounter](diagnosis_encounter.md) | 14 | 未导出 |
| [inp_cli_order_item_ext](inp_cli_order_item_ext.md) | 76 | 未导出 |
| [inpat_admitted](inpat_admitted.md) | 17 | 未导出 |
| [mahp_dmts_cost](mahp_dmts_cost.md) | 85 | 未导出 |
| [mras_business_death](mras_business_death.md) | 46 | 未导出 |
| [outpatient_encounter](outpatient_encounter.md) | 98 | 未导出 |
| [outpatient_record](outpatient_record.md) | 100 | 未导出 |

不宣称本索引为全部数据库模型；数据库 catalog、正式版本与业务语义仍需核实。
