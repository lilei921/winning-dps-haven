# supply_dict_storage

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `supply_dict_storage` |
| 对象类型 | TABLE |
| 表注释 | 字典物资库房 |
| 字段数 | 30 |
| 主键 | `storage_no`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `storage_no` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `storage_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `pinyin` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 4 | `wubi` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 5 | `storage_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `account_cost_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 7 | `temp_close_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 8 | `space_manage_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 9 | `receive_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 10 | `auto_return_day_qty` | integer | — | — | — | 否 | 否 | — | — |
| 11 | `set_user_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 12 | `oprt_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `oprt_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `oprt_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `oprt_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 16 | `in_method_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 17 | `enable_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `note` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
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

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；30 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
