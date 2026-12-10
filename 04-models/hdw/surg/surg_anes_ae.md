# surg_anes_ae

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `surg_anes_ae` |
| 对象类型 | TABLE |
| 表注释 | 手术麻醉不良事件 |
| 字段数 | 63 |
| 主键 | `surg_anes_ae`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `surg_anes_ae` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `surg_exec_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `surg_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 9 | `ae_find_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `ae_find_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `ae_find_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `ae_find_desc` | text | — | — | — | 否 | 否 | — | — |
| 13 | `ae_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `ae_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `ae_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `ae_type_desc` | text | — | — | — | 否 | 否 | — | — |
| 17 | `surg_process_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `surg_process_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `surg_process_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `surg_process_desc` | text | — | — | — | 否 | 否 | — | — |
| 21 | `work_process_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `work_process_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `work_process_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `work_process_desc` | text | — | — | — | 否 | 否 | — | — |
| 25 | `ae_personal_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `ae_personal_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `ae_personal_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 28 | `ae_personal_desc` | text | — | — | — | 否 | 否 | — | — |
| 29 | `ae_device_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `ae_device_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `ae_device_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 32 | `ae_device_desc` | text | — | — | — | 否 | 否 | — | — |
| 33 | `ae_comm_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `ae_comm_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `ae_comm_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 36 | `ae_comm_desc` | text | — | — | — | 否 | 否 | — | — |
| 37 | `ae_other_desc` | text | — | — | — | 否 | 否 | — | — |
| 38 | `no_intervention_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `no_intervention_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `no_intervention_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 41 | `no_intervention_desc` | text | — | — | — | 否 | 否 | — | — |
| 42 | `med_intervention_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `med_intervention_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `med_intervention_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 45 | `med_intervention_desc` | text | — | — | — | 否 | 否 | — | — |
| 46 | `other_intervention_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `other_intervention_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `other_intervention_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 49 | `other_intervention_desc` | text | — | — | — | 否 | 否 | — | — |
| 50 | `post_pat_condition_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 51 | `other_desc` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 53 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 54 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 55 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 56 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 57 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 58 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 59 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 60 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 61 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 62 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 63 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；63 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
