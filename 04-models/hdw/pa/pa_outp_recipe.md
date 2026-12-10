# pa_outp_recipe

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `pa_outp_recipe` |
| 对象类型 | TABLE |
| 表注释 | 处方药师审核-门急诊处方记录 |
| 字段数 | 57 |
| 主键 | `recipe_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `recipe_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `recipe_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `current_recipe_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 10 | `recipe_reason_desc` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 11 | `recipe_doc_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `recipe_doc_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `recipe_doc_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 14 | `recipe_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `recipe_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 16 | `recipe_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `clin_area_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `clin_area_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `recipe_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 20 | `recipe_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `recipe_type_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 22 | `recipe_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `audit_status_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `audit_status_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 25 | `audit_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `audit_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `audit_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `audit_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 29 | `audit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 30 | `re_audit_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `re_audit_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `re_audit_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 33 | `re_audit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 34 | `interv_status_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `interv_status_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 36 | `interv_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `emergency_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `return_msg_desc` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 39 | `audit_count` | smallint | — | — | — | 否 | 否 | — | — |
| 40 | `expire_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 41 | `expire_print_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 42 | `rslt_desc` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 43 | `source_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 44 | `iv_rx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 47 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 48 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 49 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 50 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 51 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 53 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 54 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 55 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 56 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；57 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
