# inp_encounter_bed

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `inp_encounter_bed` |
| 对象类型 | TABLE |
| 表注释 | 住院就诊当前床位信息 |
| 字段数 | 47 |
| 主键 | `inpat_encounter_bed_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `inpat_encounter_bed_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `inpat_bed_service_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `bed_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `bed_show_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `bed_active_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `bed_category` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `admitted_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 9 | `admitted_to_ward_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 10 | `current_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `current_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `current_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `current_ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `current_ward_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `current_ward_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `inpat_room_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `inpat_room_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `inpat_room_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `current_medical_group_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `current_medical_group_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `current_medical_group_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 22 | `current_nurse_group_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `current_nurse_group_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `current_nurse_group_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `biz_role_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `imrn` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 29 | `pinyin` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `wubi` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `inpatient_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `inpatient_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `inpatient_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 34 | `seq_no` | smallint | — | — | — | 否 | 否 | — | — |
| 35 | `bed_rent_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 37 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 38 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 39 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 40 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 41 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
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
