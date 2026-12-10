# chart_item_value_vital_sign

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `chart_item_value_vital_sign` |
| 对象类型 | TABLE |
| 表注释 | 护理文书项体征项目 |
| 字段数 | 40 |
| 主键 | `chart_item_value_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `chart_item_value_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `chart_item_value_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `chart_main_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `chart_main_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 11 | `inpatient_day_count` | numeric(8,2) | — | 8 | 2 | 否 | 否 | — | — |
| 12 | `post_surg_day_count` | numeric(8,2) | — | 8 | 2 | 否 | 否 | — | — |
| 13 | `chart_item_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `chart_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `chart_item_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `chart_item_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 17 | `string_value` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 18 | `long_value` | numeric(19,0) | — | 19 | 0 | 否 | 否 | — | — |
| 19 | `number_value` | numeric(19,5) | — | 19 | 5 | 否 | 否 | — | — |
| 20 | `value_unit` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `value_null_reason` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 22 | `chart_item_value_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `chart_item_value_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `chart_item_value_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `import_chart_item_value_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `input_by_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `input_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `input_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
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
