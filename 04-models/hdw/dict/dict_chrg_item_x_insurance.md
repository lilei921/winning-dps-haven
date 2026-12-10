# dict_chrg_item_x_insurance

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `dict_chrg_item_x_insurance` |
| 对象类型 | TABLE |
| 表注释 | 字典-收费项目与医疗保险对应关系 |
| 字段数 | 21 |
| 主键 | `chrg_item_id`、`insurance_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `serial_no` | integer | — | — | — | 否 | 是 | nextval('dict_chrg_item_x_insurance_serial_no_seq'::regclass) | — |
| 2 | `chrg_item_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 3 | `chrg_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `chrg_item_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `insurance_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 6 | `insurance_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `insurance_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `insur_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `insur_item_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 10 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 11 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 12 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 13 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 14 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 15 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 17 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 18 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 19 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 20 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；21 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
