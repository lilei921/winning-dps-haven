# hai_qctag_dial_rec

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `hai_qctag_dial_rec` |
| 对象类型 | TABLE |
| 表注释 | 院感专项_院内透析记录 |
| 字段数 | 48 |
| 主键 | `hai_dial_rec_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hai_dial_rec_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `dial_exec_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `dial_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `dial_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 14 | `dial_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `dial_session` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 16 | `dial_beg_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `dial_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 18 | `dial_duration` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 19 | `heparin_dose` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 20 | `dial_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `dial_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `dial_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `vas_cath_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `vas_cath_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `vas_cath_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 26 | `hbv_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `hcv_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `hiv_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `syphilis_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `new_pat_test_bbi_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `test_bbi_e6m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `hbv_turn_positive_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `hcv_turn_positive_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 38 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 40 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 41 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 42 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 43 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 44 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 45 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 46 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 47 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；48 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
