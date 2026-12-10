# dict_surg_operation

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `dict_surg_operation` |
| 对象类型 | TABLE |
| 表注释 | 字典-手术操作 |
| 字段数 | 42 |
| 主键 | `surg_operation_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `serial_no` | integer | — | — | — | 否 | 是 | nextval('dict_surg_operation_serial_no_seq'::regclass) | — |
| 2 | `surg_operation_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 3 | `surg_operation_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `surg_operation_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `nation_icd9_cm3_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `surg_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `surg_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `surg_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `surg_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `surg_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `pinyin` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `wubi` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `nursing_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `nursing_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `surg_level_hosp_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `surg_level_hosp_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `category_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `category_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `category_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `stat_standard_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `stat_standard_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 22 | `source_serial_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 25 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 26 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 27 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 28 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 29 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 31 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 32 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 33 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 34 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `surg_4digit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `oper_l1_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `oper_l2_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `oper_l3_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `oper_l4_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `registered_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `actual_performed_flag` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；42 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
