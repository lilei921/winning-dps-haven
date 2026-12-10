# hai_inp_antibiosis_med_use

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `hai_inp_antibiosis_med_use` |
| 对象类型 | TABLE |
| 表注释 | 抗菌药物使用记录 |
| 字段数 | 44 |
| 主键 | `inp_antibiosis_med_use_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `inp_antibiosis_med_use_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `dept_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 5 | `ward_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 6 | `doctor_by` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 7 | `code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 8 | `name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `purpose_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 10 | `order_type_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 11 | `order_num` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 12 | `order_begin_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 13 | `order_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 14 | `execution_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 15 | `usage_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 16 | `usage_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `antibiosis_level_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 18 | `submit_flag` | character varying(4) | 4 | — | — | 否 | 否 | — | — |
| 19 | `submit_positive_flag` | character varying(4) | 4 | — | — | 否 | 否 | — | — |
| 20 | `bfr_use_antibiosis_submit_flag` | character varying(4) | 4 | — | — | 否 | 否 | — | — |
| 21 | `blood_culture_submit_flag` | character varying(4) | 4 | — | — | 否 | 否 | — | — |
| 22 | `surgery_med_flag` | character varying(4) | 4 | — | — | 否 | 否 | — | — |
| 23 | `preoperative_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 24 | `surgery_begin_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 25 | `surgery_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 26 | `record_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 27 | `bfr_bld_culture_submit_flag` | character varying(4) | 4 | — | — | 否 | 否 | — | — |
| 28 | `surgery_room_flag` | character varying(4) | 4 | — | — | 否 | 否 | — | — |
| 29 | `frequency_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 30 | `frequency_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `single_dose` | numeric(14,6) | — | 14 | 6 | 否 | 否 | — | — |
| 32 | `single_unit` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 33 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 34 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 35 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 36 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 37 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 38 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 40 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 41 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 42 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 43 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；44 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
