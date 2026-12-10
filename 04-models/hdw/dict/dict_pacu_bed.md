# dict_pacu_bed

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `dict_pacu_bed` |
| 对象类型 | TABLE |
| 表注释 | 字典-复苏室床位 |
| 字段数 | 32 |
| 主键 | `pacu_bed_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `serial_no` | integer | — | — | — | 否 | 是 | nextval('dict_pacu_bed_serial_no_seq'::regclass) | — |
| 2 | `pacu_bed_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 3 | `pacu_bed_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `pacu_bed_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `pinyin` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `wubi` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `ward_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `ward_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `location_desc` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 17 | `stat_standard_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `stat_standard_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `source_serial_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 22 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 23 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 24 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 25 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 26 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 28 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 29 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 30 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 31 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；32 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
