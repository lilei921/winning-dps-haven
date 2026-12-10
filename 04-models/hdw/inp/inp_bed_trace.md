# inp_bed_trace

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `inp_bed_trace` |
| 对象类型 | TABLE |
| 表注释 | 住院床位历史记录 |
| 字段数 | 51 |
| 主键 | `inpat_bed_trace_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `inpat_bed_trace_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `inpat_bed_trace_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `inpat_enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 10 | `end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 11 | `adm_room_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `adm_room_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 13 | `adm_room_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `bed_service_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `bed_service_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `bed_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 17 | `bed_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `bed_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `bed_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `virtual_bed_number` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 21 | `bed_occupancy_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `bed_occupancy_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `bed_occupancy_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `bed_access_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `bed_access_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `bed_access_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `admission_operated_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `admission_operated_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `admission_operated_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 30 | `discharg_operated_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `discharg_operated_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `discharg_operated_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 33 | `ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `ward_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `ward_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 36 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 39 | `bed_rent_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 41 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 42 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 43 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 44 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 45 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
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
