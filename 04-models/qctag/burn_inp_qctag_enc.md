# burn_inp_qctag_enc

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `burn_inp_qctag_enc` |
| 对象类型 | TABLE |
| 表注释 | 烧伤医美_烧伤住院就诊事实表 |
| 字段数 | 47 |
| 主键 | `encounter_id`、`sys_soid`、`hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `encounter_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 3 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 4 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `birth_date` | date | — | — | — | 否 | 否 | — | — |
| 10 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 15 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `admit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `discharge_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 18 | `first_exam_ther_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 19 | `first_trans_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 20 | `mahp_upload_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 21 | `total_cost` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 22 | `inp_48h_trans_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `inp_8h_ord_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `high_abn_cost_pat_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `death_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 27 | `irrev_disch_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `med_dispute_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `inp_day_count` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 30 | `burn_dept_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `burn_delay_resusc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `burn_trach_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `burn_mv_ther_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `burn_death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 40 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 41 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 42 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 43 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 44 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 45 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 46 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；47 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
