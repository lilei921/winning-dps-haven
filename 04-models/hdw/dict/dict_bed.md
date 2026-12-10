# dict_bed

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `dict_bed` |
| 对象类型 | TABLE |
| 表注释 | 字典-床位 |
| 字段数 | 64 |
| 主键 | `bed_id`、`ward_id`、`room_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `serial_no` | integer | — | — | — | 否 | 是 | nextval('dict_bed_serial_no_seq'::regclass) | — |
| 2 | `bed_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 3 | `bed_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `bed_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `bed_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `bed_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `bed_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `bed_status_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `bed_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `bed_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 14 | `pinyin` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `wubi` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `branch_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `branch_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `branch_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `ward_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 20 | `ward_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `ward_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 22 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `room_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 26 | `room_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `room_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 28 | `room_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `room_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `room_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 31 | `medical_team_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `medical_team_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `medical_team_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 34 | `bed_attribute_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `bed_attribute_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `bed_attribute_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 37 | `bed_age_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `bed_age_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `bed_age_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 40 | `bed_sex_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `bed_sex_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `bed_sex_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 43 | `borrow_bed_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `bed_charge_ser_nob_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `ref_price` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `location_desc` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 47 | `stat_standard_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `stat_standard_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 49 | `source_serial_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 52 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 53 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 54 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 55 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 56 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 58 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 59 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 60 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 61 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 62 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 63 | `dent_unit_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 64 | `burn_dept_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；64 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
