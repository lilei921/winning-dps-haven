# hai_inp_encounter

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `hai_inp_encounter` |
| 对象类型 | TABLE |
| 表注释 | 住院患者就诊信息表 |
| 字段数 | 44 |
| 主键 | `inp_encounter_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `inp_encounter_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `biz_role_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_count` | integer | — | — | — | 否 | 否 | — | — |
| 6 | `biz_role_in_ward_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 7 | `biz_role_out_ward_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 8 | `biz_role_begin_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 9 | `biz_role_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 10 | `current_ward_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 11 | `current_ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `out_ward_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 13 | `out_ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `dept_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 15 | `dept_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 16 | `out_dept_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 17 | `out_dept_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 18 | `doctor_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `doctor_by_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `biz_role_status` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 21 | `bed_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 22 | `baby_flag` | character varying(4) | 4 | — | — | 否 | 否 | — | — |
| 23 | `critical_level` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 24 | `settlement` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 25 | `biz_role_outcome` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 26 | `medical_record_num` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `has_infect_flag` | character varying(4) | 4 | — | — | 否 | 否 | — | — |
| 28 | `has_resis_flag` | character varying(4) | 4 | — | — | 否 | 否 | — | — |
| 29 | `has_used_flag` | character varying(4) | 4 | — | — | 否 | 否 | — | — |
| 30 | `data_timestamp` | bigint | — | — | — | 否 | 否 | — | — |
| 31 | `third_num` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 32 | `current_record_at` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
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
