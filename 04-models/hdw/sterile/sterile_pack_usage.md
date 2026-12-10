# sterile_pack_usage

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `sterile_pack_usage` |
| 对象类型 | TABLE |
| 表注释 | 消毒包使用记录表 |
| 字段数 | 42 |
| 主键 | `sterile_pack_usage_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `sterile_pack_usage_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `sterile_pack_usage_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `outp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `inp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `newborn_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `pack_type_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `pack_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `pack_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `pack_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `pack_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `pack_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `pack_bar_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `pack_used_time` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 21 | `ward_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `ward_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `ward_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `dept_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `register_operator_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `register_operator_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `register_operator_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 30 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 32 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 33 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 34 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 35 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 36 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 38 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 39 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 40 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 41 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；42 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
