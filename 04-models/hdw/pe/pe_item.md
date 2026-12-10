# pe_item

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `pe_item` |
| 对象类型 | TABLE |
| 表注释 | 体检项目 |
| 字段数 | 34 |
| 主键 | `pe_item_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `pe_item_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `exam_device_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `pe_item_category_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `pe_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `pe_item_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `pinyin` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `wubi` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `seq_no` | smallint | — | — | — | 否 | 否 | — | — |
| 9 | `result_default_value` | character varying(4000) | 4000 | — | — | 否 | 否 | — | — |
| 10 | `sign_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 11 | `default_doc_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `default_doc_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `default_doc_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `memo` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 15 | `notes` | character varying(4000) | 4000 | — | — | 否 | 否 | — | — |
| 16 | `pe_guidetip_message` | character varying(4000) | 4000 | — | — | 否 | 否 | — | — |
| 17 | `limosis_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `enabled_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 19 | `blood_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 20 | `exam_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `body_site_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `labtest_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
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
