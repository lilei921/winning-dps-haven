# outp_emr_trtip_surgery

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `outp_emr_trtip_surgery` |
| 对象类型 | TABLE |
| 表注释 | 门急诊诊疗信息页手术信息 |
| 字段数 | 43 |
| 主键 | `outp_emr_trtip_surgery_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `outp_emr_trtip_surgery_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `outp_emr_trtip_surgery_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `outp_emr_trtip_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `outp_emr_trtip_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `surgery_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `surgery_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `surgery_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `surgery_prefix_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `surgery_suffix_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 10 | `surgery_beg_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 11 | `surgery_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 12 | `surgery_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `surgery_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `surgery_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `oper_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `oper_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 17 | `oper_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `surgery_chief_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `surgery_chief_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `surgery_chief_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `anes_mode_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `anes_mode_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 23 | `anes_mode_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `anes_doct_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `anes_doct_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 26 | `anes_doct_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `primary_surgery_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `cli_order_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `cli_order_item_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `enabled_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `seq_no` | integer | — | — | — | 否 | 否 | — | — |
| 32 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 33 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 34 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 35 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 36 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 37 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 39 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 40 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 41 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 42 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；43 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
