# enc_subject_service

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `enc_subject_service` |
| 对象类型 | TABLE |
| 表注释 | 就诊科目服务 |
| 字段数 | 46 |
| 主键 | `ess_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `ess_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `clinic_area_ess_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `ess_expiry_date_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `ess_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `ess_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `ess_name_2nd` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `ess_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 8 | `register_category_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `register_category_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `register_category_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `pinyin` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `wubi` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `branch_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `branch_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `branch_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `enc_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `enc_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `enc_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `medical_team_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `medical_team_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `medical_team_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 22 | `ess_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `ess_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `ess_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `ess_generic_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `triage_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `enabled_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `single_encounter_mode_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `encounter_mode_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `appointment_num_take_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `handle_slot_cnl_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `stat_standard_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `stat_standard_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 34 | `source_serial_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 36 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 37 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 38 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 39 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 40 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 42 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 43 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 44 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 45 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；46 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
