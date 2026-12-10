# dict_inp_room

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `dict_inp_room` |
| 对象类型 | TABLE |
| 表注释 | 字典-住院病房 |
| 字段数 | 40 |
| 主键 | `inp_room_id`、`ward_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `serial_no` | integer | — | — | — | 否 | 是 | nextval('dict_inp_room_serial_no_seq'::regclass) | — |
| 2 | `inp_room_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 3 | `inp_room_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `inp_room_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `branch_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `branch_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `branch_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `ward_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 9 | `ward_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `ward_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 14 | `room_grade_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `room_grade_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `room_grade_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `room_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `room_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `room_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `room_class_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `room_class_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `room_class_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `virtual_room_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `location_desc` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 25 | `stat_standard_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `stat_standard_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `source_serial_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 30 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 31 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 32 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 33 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 34 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 36 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 37 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 38 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 39 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；40 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
