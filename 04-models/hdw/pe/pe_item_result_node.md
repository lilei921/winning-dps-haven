# pe_item_result_node

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `pe_item_result_node` |
| 对象类型 | TABLE |
| 表注释 | 体检项目结果节点 |
| 字段数 | 34 |
| 主键 | `pe_item_node_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `pe_item_node_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `pe_item_node_no` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 3 | `pe_item_node_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 4 | `pe_item_node_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `pe_item_parent_node_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `max_limit_value` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 7 | `min_limit_value` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 8 | `pinyin` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `wubi` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `result_data_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `result_edit_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `result_precision` | smallint | — | — | — | 否 | 否 | — | — |
| 13 | `result_unit` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `default_value` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 15 | `gender_limit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `seq_no` | smallint | — | — | — | 否 | 否 | — | — |
| 17 | `memo` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 18 | `custom_category` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 19 | `show_detail_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 20 | `null_allowed_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 21 | `enabled_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 22 | `pe_item_category_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 24 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 25 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 26 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 27 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 28 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 30 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 31 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 32 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 33 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；34 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
