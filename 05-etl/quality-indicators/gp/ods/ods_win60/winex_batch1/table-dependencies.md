# winex_batch1 — 表依赖与模型补充清单

> 本清单仅描述 2026-12-01 配置证据；2026-12-09 新导出尚未解析比对，不作为新版本依赖结论。

解析日期：2026-12-01。依据 [原始 Excel](https://github.com/lilei921/winning-dps-haven/blob/21b4c5dd66219ac749e851fe8e51afea0bf9db41/05-etl/quality-indicators/ods/winex_batch1_20261201174934.xlsx) 及 [winex_batch1_20261201.json](winex_batch1_20261201.json) 的 `etl_task`、`etl_task_table`、`etl_task_step`。本文件登记表级依赖；字段级模型已从 DF 作业快照提取并链接至 03-sources / 04-models。

## 作业及数据源

- Job：`winex_batch1`，ID：`531113470091264`。
- 源端：`WINEX`（Oracle），数据库 `winex_rc_991827`，schema `WINDBA`，数据源 ID：`331582246938951681`。
- 目标端：`HDW_greenplum_GA`（Greenplum），数据库 `HOSPITAL_HDW_GA2604`，schema `ods_win60`，数据源 ID：`331555549422239744`。
- 15 个 Task，每个包含一个 TableInput 和一个 TableOutput；按 task_id、table_id、schema_name、table_name、datasource_id 交叉核对，源/目标表以真实配置为准。
- 15 张去重来源表、15 张去重目标表，合计 30 张模型已从 DF 快照提取（待 catalog 核实）。保留源端大小写，MCP 按对应数据源和 schema.table 核实/补充，不需从零重建。

- 15 个 Task 均按源表 `MODIFIED_AT BETWEEN ${lowerbound} AND ${upperbound}` 增量读取，目标写入模式均为 `merge`；共 889 条字段映射。

## Task 与源/目标表

| Task | Task ID | 来源表 | 目标表 | 写入模式 |
| --- | --- | --- | --- | --- |
| `appointment` | `531113470242816` | `WINDBA.APPOINTMENT` | `ods_win60.appointment` | `merge` |
| `outpatient_encounter` | `531115484168192` | `WINDBA.OUTPATIENT_ENCOUNTER` | `ods_win60.outpatient_encounter` | `merge` |
| `outpatient_record` | `531128499130368` | `WINDBA.OUTPATIENT_RECORD` | `ods_win60.outpatient_record` | `merge` |
| `chart_item_value` | `531346343841792` | `WINDBA.CHART_ITEM_VALUE` | `ods_win60.chart_item_value` | `merge` |
| `chart_main` | `531346348408832` | `WINDBA.CHART_MAIN` | `ods_win60.chart_main` | `merge` |
| `clibasic_surg_enc_info` | `531346353057792` | `WINDBA.CLIBASIC_SURG_ENC_INFO` | `ods_win60.clibasic_surg_enc_info` | `merge` |
| `clinical_order` | `531346357600256` | `WINDBA.CLINICAL_ORDER` | `ods_win60.clinical_order` | `merge` |
| `clinical_order_item` | `531346362138624` | `WINDBA.CLINICAL_ORDER_ITEM` | `ods_win60.clinical_order_item` | `merge` |
| `cycle_emergency_rescue_status` | `531346366730240` | `WINDBA.CYCLE_EMERGENCY_RESCUE_STATUS` | `ods_win60.cycle_emergency_rescue_status` | `merge` |
| `diagnosis_encounter` | `531346371035136` | `WINDBA.DIAGNOSIS_ENCOUNTER` | `ods_win60.diagnosis_encounter` | `merge` |
| `mras_business_death` | `533809439539200` | `WINDBA.MRAS_BUSINESS_DEATH` | `ods_win60.mras_business_death` | `merge` |
| `clibasic_surgery` | `533809444134912` | `WINDBA.CLIBASIC_SURGERY` | `ods_win60.clibasic_surgery` | `merge` |
| `inp_cli_order_item_ext` | `533809448824832` | `WINDBA.INP_CLI_ORDER_ITEM_EXT` | `ods_win60.inp_cli_order_item_ext` | `merge` |
| `mahp_dmts_cost` | `533809453719552` | `WINDBA.MAHP_DMTS_COST` | `ods_win60.mahp_dmts_cost` | `merge` |
| `inpat_admitted` | `533809458233344` | `WINDBA.INPAT_ADMITTED` | `ods_win60.inpat_admitted` | `merge` |

## 来源表清单（15 张，去重）

| 来源表 | 依赖 Task | 模型快照 |
| --- | --- | --- |
| `WINDBA.APPOINTMENT` | appointment | [50 字段（待核实）](../../../../../../03-sources/his/winning/winex/v6.0/models/APPOINTMENT.md) |
| `WINDBA.CHART_ITEM_VALUE` | chart_item_value | [47 字段（待核实）](../../../../../../03-sources/his/winning/winex/v6.0/models/CHART_ITEM_VALUE.md) |
| `WINDBA.CHART_MAIN` | chart_main | [90 字段（待核实）](../../../../../../03-sources/his/winning/winex/v6.0/models/CHART_MAIN.md) |
| `WINDBA.CLIBASIC_SURGERY` | clibasic_surgery | [40 字段（待核实）](../../../../../../03-sources/his/winning/winex/v6.0/models/CLIBASIC_SURGERY.md) |
| `WINDBA.CLIBASIC_SURG_ENC_INFO` | clibasic_surg_enc_info | [48 字段（待核实）](../../../../../../03-sources/his/winning/winex/v6.0/models/CLIBASIC_SURG_ENC_INFO.md) |
| `WINDBA.CLINICAL_ORDER` | clinical_order | [101 字段（待核实）](../../../../../../03-sources/his/winning/winex/v6.0/models/CLINICAL_ORDER.md) |
| `WINDBA.CLINICAL_ORDER_ITEM` | clinical_order_item | [63 字段（待核实）](../../../../../../03-sources/his/winning/winex/v6.0/models/CLINICAL_ORDER_ITEM.md) |
| `WINDBA.CYCLE_EMERGENCY_RESCUE_STATUS` | cycle_emergency_rescue_status | [35 字段（待核实）](../../../../../../03-sources/his/winning/winex/v6.0/models/CYCLE_EMERGENCY_RESCUE_STATUS.md) |
| `WINDBA.DIAGNOSIS_ENCOUNTER` | diagnosis_encounter | [12 字段（待核实）](../../../../../../03-sources/his/winning/winex/v6.0/models/DIAGNOSIS_ENCOUNTER.md) |
| `WINDBA.INPAT_ADMITTED` | inpat_admitted | [15 字段（待核实）](../../../../../../03-sources/his/winning/winex/v6.0/models/INPAT_ADMITTED.md) |
| `WINDBA.INP_CLI_ORDER_ITEM_EXT` | inp_cli_order_item_ext | [74 字段（待核实）](../../../../../../03-sources/his/winning/winex/v6.0/models/INP_CLI_ORDER_ITEM_EXT.md) |
| `WINDBA.MAHP_DMTS_COST` | mahp_dmts_cost | [83 字段（待核实）](../../../../../../03-sources/his/winning/winex/v6.0/models/MAHP_DMTS_COST.md) |
| `WINDBA.MRAS_BUSINESS_DEATH` | mras_business_death | [44 字段（待核实）](../../../../../../03-sources/his/winning/winex/v6.0/models/MRAS_BUSINESS_DEATH.md) |
| `WINDBA.OUTPATIENT_ENCOUNTER` | outpatient_encounter | [96 字段（待核实）](../../../../../../03-sources/his/winning/winex/v6.0/models/OUTPATIENT_ENCOUNTER.md) |
| `WINDBA.OUTPATIENT_RECORD` | outpatient_record | [98 字段（待核实）](../../../../../../03-sources/his/winning/winex/v6.0/models/OUTPATIENT_RECORD.md) |

## 目标表清单（15 张，去重）

| 目标表 | 依赖 Task | 模型快照 |
| --- | --- | --- |
| `ods_win60.appointment` | appointment | [52 字段（待核实）](../../../../../../04-models/ods_win60/appointment.md) |
| `ods_win60.chart_item_value` | chart_item_value | [49 字段（待核实）](../../../../../../04-models/ods_win60/chart_item_value.md) |
| `ods_win60.chart_main` | chart_main | [92 字段（待核实）](../../../../../../04-models/ods_win60/chart_main.md) |
| `ods_win60.clibasic_surg_enc_info` | clibasic_surg_enc_info | [50 字段（待核实）](../../../../../../04-models/ods_win60/clibasic_surg_enc_info.md) |
| `ods_win60.clibasic_surgery` | clibasic_surgery | [42 字段（待核实）](../../../../../../04-models/ods_win60/clibasic_surgery.md) |
| `ods_win60.clinical_order` | clinical_order | [103 字段（待核实）](../../../../../../04-models/ods_win60/clinical_order.md) |
| `ods_win60.clinical_order_item` | clinical_order_item | [65 字段（待核实）](../../../../../../04-models/ods_win60/clinical_order_item.md) |
| `ods_win60.cycle_emergency_rescue_status` | cycle_emergency_rescue_status | [37 字段（待核实）](../../../../../../04-models/ods_win60/cycle_emergency_rescue_status.md) |
| `ods_win60.diagnosis_encounter` | diagnosis_encounter | [14 字段（待核实）](../../../../../../04-models/ods_win60/diagnosis_encounter.md) |
| `ods_win60.inp_cli_order_item_ext` | inp_cli_order_item_ext | [76 字段（待核实）](../../../../../../04-models/ods_win60/inp_cli_order_item_ext.md) |
| `ods_win60.inpat_admitted` | inpat_admitted | [17 字段（待核实）](../../../../../../04-models/ods_win60/inpat_admitted.md) |
| `ods_win60.mahp_dmts_cost` | mahp_dmts_cost | [85 字段（待核实）](../../../../../../04-models/ods_win60/mahp_dmts_cost.md) |
| `ods_win60.mras_business_death` | mras_business_death | [46 字段（待核实）](../../../../../../04-models/ods_win60/mras_business_death.md) |
| `ods_win60.outpatient_encounter` | outpatient_encounter | [98 字段（待核实）](../../../../../../04-models/ods_win60/outpatient_encounter.md) |
| `ods_win60.outpatient_record` | outpatient_record | [100 字段（待核实）](../../../../../../04-models/ods_win60/outpatient_record.md) |

## 验证范围

- 25 个 Sheet 的表头和列序与 DF export-schema.json 一致；非空表全部转换，BIGINT 保持字符串，整数按类型保存，Excel 日期转为无时区 ISO 时间（4111 个单元格），14 个科学计数法整数按精确十进制转换。原始 Excel 保留。
- 本批为普通库表同步，不是 ExecuteScript 作业，无独立 SQL 脚本需要拆分；过滤条件、列映射与节点连线保留在 JSON。
- 已按表 ID 关联全部 1,822 条字段记录：源端 896、目标端 926，输出 30 份表级 Markdown。源系统版本未登记，源模型已统一归入 WiNEX v6.0；目标按独立 ODS 模型目录 04-models/ods_win60 组织。字段级模型不等同数据库完整 DDL。
- 未连接真实数据库，尚未通过 catalog 核实模型结构或执行 DF 导入回放。
