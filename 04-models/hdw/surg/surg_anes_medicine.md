# surg_anes_medicine

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `surg_anes_medicine` |
| 对象类型 | TABLE |
| 表注释 | 手术麻醉用药 |
| 字段数 | 49 |
| 主键 | `surg_med_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `surg_med_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `surg_exec_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `anes_exec_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `outp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `inp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `source_record_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `input_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 14 | `cli_order_doc_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `cli_order_doc_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `cli_order_doc_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `medicine_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `medicine_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `medicine_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 20 | `medicine_spec` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `medicine_use_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 22 | `medicine_use_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 23 | `med_dosage_per_use` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 24 | `med_dosage_unit` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 25 | `med_qty` | numeric(12,4) | — | 12 | 4 | 否 | 否 | — | — |
| 26 | `med_qty_unit` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 27 | `med_use_method_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `med_use_method_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `med_use_method_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 30 | `surg_stage_med_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `surg_stage_med_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `surg_stage_med_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 33 | `anes_med_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `anes_induce_med_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `med_frequency_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `med_frequency_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `med_frequency_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 38 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 39 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 40 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 41 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 42 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 43 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 45 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 46 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 47 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 48 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；49 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
