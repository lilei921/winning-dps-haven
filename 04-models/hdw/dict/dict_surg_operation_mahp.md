# dict_surg_operation_mahp

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `dict_surg_operation_mahp` |
| 对象类型 | TABLE |
| 表注释 | 字典-病案首页手术操作 |
| 字段数 | 37 |
| 主键 | `surg_operation_mahp_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `serial_no` | integer | — | — | — | 否 | 是 | nextval('dict_surg_operation_mahp_serial_no_seq'::regclass) | — |
| 2 | `surg_operation_mahp_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 3 | `surg_operation_mahp_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `surg_operation_mahp_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `surg_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `surg_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `surg_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `surg_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `surg_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 10 | `category_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `category_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `category_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `pinyin` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `wubi` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `stat_standard_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `stat_standard_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `source_serial_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 20 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 21 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 22 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 23 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 24 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 26 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 27 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 28 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 29 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `surg_4digit_mahp_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `oper_l1_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `oper_l2_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `oper_l3_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `oper_l4_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `registered_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `actual_performed_flag` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；37 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
