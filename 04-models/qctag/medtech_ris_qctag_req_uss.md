# medtech_ris_qctag_req_uss

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `medtech_ris_qctag_req_uss` |
| 对象类型 | TABLE |
| 表注释 | 检查质量标签表_超声申请记录 |
| 字段数 | 39 |
| 主键 | `medtech_ris_req_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `medtech_ris_req_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `mrn` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `his_req_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `medtech_ris_req_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `medtech_rpt_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `medtech_rpt_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `medtech_rpt_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 10 | `uss_req_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 11 | `req_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 12 | `inspection_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 13 | `comp_req_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 14 | `comp_48h_req_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 15 | `current_status` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 16 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 19 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 21 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 22 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 23 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 24 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 25 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 26 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 27 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 28 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 34 | `req_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `req_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 36 | `req_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `exec_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `exec_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 39 | `exec_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；39 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
