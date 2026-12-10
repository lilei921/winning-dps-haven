# hai_qctag_inp_oper

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `hai_qctag_inp_oper` |
| 对象类型 | TABLE |
| 表注释 | 院感专项_手术操作业务表 |
| 字段数 | 51 |
| 主键 | `hai_inp_oper_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hai_inp_oper_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `surg_exec_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `newborn_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 9 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 10 | `birth_date` | date | — | — | — | 否 | 否 | — | — |
| 11 | `record_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 12 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 14 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `surgeon_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `surgeon_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `surgeon_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `anes_asa_grade_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `anes_asa_grade_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `anes_asa_grade_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `surg_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 22 | `surg_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 23 | `surg_oprt_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `surg_oprt_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `surg_oprt_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 26 | `surg_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `surg_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `surg_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 29 | `surgical_incision_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `surgical_incision_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `surgical_incision_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 32 | `cw1_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `implant_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `artificial_implant_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `infected_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `abx_prevent_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 41 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 43 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 44 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 45 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 46 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 47 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 48 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 49 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 50 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；51 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
