# chart_item_value

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `chart_item_value` |
| 对象类型 | TABLE |
| 表注释 | 护理文书项值 |
| 字段数 | 54 |
| 主键 | `chart_item_value_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `chart_item_value_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `chart_item_value_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `chart_main_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `chart_main_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `chart_main_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 12 | `chart_list_main_item_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `chart_list_main_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `chart_list_main_item_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 15 | `chart_list_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `chart_list_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `chart_list_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 18 | `chart_list_object_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `chart_item_data_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `chart_item_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `chart_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `chart_item_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `chart_item_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 24 | `chart_item_object_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `chart_item_data_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `string_value` | character varying(4000) | 4000 | — | — | 否 | 否 | — | — |
| 27 | `long_value` | numeric(19,0) | — | 19 | 0 | 否 | 否 | — | — |
| 28 | `number_value` | numeric(19,5) | — | 19 | 5 | 否 | 否 | — | — |
| 29 | `datetime_value` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 30 | `date_value` | date | — | — | — | 否 | 否 | — | — |
| 31 | `time_value` | character varying(10) | 10 | — | — | 否 | 否 | — | — |
| 32 | `value_null_reason` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 33 | `chart_assess_item_option_score` | numeric(4,1) | — | 4 | 1 | 否 | 否 | — | — |
| 34 | `chart_item_value_content` | character varying(4000) | 4000 | — | — | 否 | 否 | — | — |
| 35 | `chart_item_value_content_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `chart_item_value_content_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 37 | `chart_item_value_custom_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 38 | `seq_no` | smallint | — | — | — | 否 | 否 | — | — |
| 39 | `chart_item_value_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `chart_item_value_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `chart_item_value_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 42 | `import_chart_item_value_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 44 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 45 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 46 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 47 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 48 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 50 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 51 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 52 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 53 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；54 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
