# inp_bed_use_daily

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `inp_bed_use_daily` |
| 对象类型 | TABLE |
| 表注释 | 患者占床统计日报 |
| 字段数 | 46 |
| 主键 | `stat_date_at`、`bed_service_id`、`person_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `stat_date_at` | character varying(8) | 8 | — | — | 是 | 是 | — | — |
| 2 | `bed_service_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 3 | `bed_service_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `bed_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 5 | `bed_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `bed_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `bed_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `bed_occupancy_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `bed_occupancy_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `bed_occupancy_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `adm_room_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `adm_room_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 13 | `adm_room_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `inpat_enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `person_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 20 | `identity_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `identity_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `identity_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `identity_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `biz_role_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `first_admitted_to_ward_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 26 | `admitted_to_ward_route_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `admitted_to_ward_route_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `admitted_to_ward_route_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 29 | `current_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `current_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 31 | `current_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `current_ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `current_ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 34 | `current_ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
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
