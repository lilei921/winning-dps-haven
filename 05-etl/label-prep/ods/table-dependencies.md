# winex_batch1 — 表依赖与模型补充清单

解析日期：2026-12-01。依据 [原始 Excel](winex_batch1_20261201174934.xlsx) 及 [winex_batch1.json](winex_batch1.json) 的 `etl_task`、`etl_task_table`、`etl_task_step`。本文件登记表级依赖，不是模型定义。

## 作业及数据源

- Job：`winex_batch1`，ID：`531113470091264`。
- 源端：`WINEX`（Oracle），数据库 `winex_rc_991827`，schema `WINDBA`，数据源 ID：`331582246938951681`。
- 目标端：`HDW_greenplum_GA`（Greenplum），数据库 `HOSPITAL_HDW_GA2604`，schema `ods_win60`，数据源 ID：`331555549422239744`。
- 15 个 Task，每个包含一个 TableInput 和一个 TableOutput；按 task_id、table_id、schema_name、table_name、datasource_id 交叉核对，源/目标表以真实配置为准。
- 15 张去重来源表、15 张去重目标表，合计 30 张待补充模型。保留源端大小写，MCP 按对应数据源和 schema.table 查询。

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

| 来源表 | 依赖 Task | 模型补充 |
| --- | --- | --- |
| `WINDBA.APPOINTMENT` | appointment | 待核实 |
| `WINDBA.CHART_ITEM_VALUE` | chart_item_value | 待核实 |
| `WINDBA.CHART_MAIN` | chart_main | 待核实 |
| `WINDBA.CLIBASIC_SURGERY` | clibasic_surgery | 待核实 |
| `WINDBA.CLIBASIC_SURG_ENC_INFO` | clibasic_surg_enc_info | 待核实 |
| `WINDBA.CLINICAL_ORDER` | clinical_order | 待核实 |
| `WINDBA.CLINICAL_ORDER_ITEM` | clinical_order_item | 待核实 |
| `WINDBA.CYCLE_EMERGENCY_RESCUE_STATUS` | cycle_emergency_rescue_status | 待核实 |
| `WINDBA.DIAGNOSIS_ENCOUNTER` | diagnosis_encounter | 待核实 |
| `WINDBA.INPAT_ADMITTED` | inpat_admitted | 待核实 |
| `WINDBA.INP_CLI_ORDER_ITEM_EXT` | inp_cli_order_item_ext | 待核实 |
| `WINDBA.MAHP_DMTS_COST` | mahp_dmts_cost | 待核实 |
| `WINDBA.MRAS_BUSINESS_DEATH` | mras_business_death | 待核实 |
| `WINDBA.OUTPATIENT_ENCOUNTER` | outpatient_encounter | 待核实 |
| `WINDBA.OUTPATIENT_RECORD` | outpatient_record | 待核实 |

## 目标表清单（15 张，去重）

| 目标表 | 依赖 Task | 模型补充 |
| --- | --- | --- |
| `ods_win60.appointment` | appointment | 待核实 |
| `ods_win60.chart_item_value` | chart_item_value | 待核实 |
| `ods_win60.chart_main` | chart_main | 待核实 |
| `ods_win60.clibasic_surg_enc_info` | clibasic_surg_enc_info | 待核实 |
| `ods_win60.clibasic_surgery` | clibasic_surgery | 待核实 |
| `ods_win60.clinical_order` | clinical_order | 待核实 |
| `ods_win60.clinical_order_item` | clinical_order_item | 待核实 |
| `ods_win60.cycle_emergency_rescue_status` | cycle_emergency_rescue_status | 待核实 |
| `ods_win60.diagnosis_encounter` | diagnosis_encounter | 待核实 |
| `ods_win60.inp_cli_order_item_ext` | inp_cli_order_item_ext | 待核实 |
| `ods_win60.inpat_admitted` | inpat_admitted | 待核实 |
| `ods_win60.mahp_dmts_cost` | mahp_dmts_cost | 待核实 |
| `ods_win60.mras_business_death` | mras_business_death | 待核实 |
| `ods_win60.outpatient_encounter` | outpatient_encounter | 待核实 |
| `ods_win60.outpatient_record` | outpatient_record | 待核实 |

## 验证范围

- 25 个 Sheet 的表头和列序与 DF export-schema.json 一致；非空表全部转换，BIGINT 保持字符串，整数按类型保存，Excel 日期转为无时区 ISO 时间（4111 个单元格），14 个科学计数法整数按精确十进制转换。原始 Excel 保留。
- 本批为普通库表同步，不是 ExecuteScript 作业，无独立 SQL 脚本需要拆分；过滤条件、列映射与节点连线保留在 JSON。
- 未连接真实数据库，尚未查询模型 DDL 或执行 DF 导入回放；上述依赖不等于已验证模型存在。
