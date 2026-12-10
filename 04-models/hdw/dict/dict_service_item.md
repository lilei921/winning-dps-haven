# dict_service_item

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `dict_service_item` |
| 对象类型 | TABLE |
| 表注释 | 字典-开立项目（非药品） |
| 字段数 | 26 |
| 主键 | `service_item_id`、`service_category_code`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `serial_no` | integer | — | — | — | 否 | 是 | nextval('dict_service_item_serial_no_seq'::regclass) | — |
| 2 | `service_item_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 3 | `service_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `service_item_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `pinyin` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `wubi` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `service_category_code` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 8 | `service_category_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `service_category_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 10 | `stat_standard_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `stat_standard_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `national_med_insur_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `source_serial_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 16 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 17 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 18 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 19 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 20 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 22 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 23 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 24 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 25 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；26 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
