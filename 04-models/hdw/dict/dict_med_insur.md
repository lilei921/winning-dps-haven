# dict_med_insur

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `dict_med_insur` |
| 对象类型 | TABLE |
| 表注释 | 字典-院内医疗保险 |
| 字段数 | 36 |
| 主键 | `med_insur_id`、`med_insur_category_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `serial_no` | integer | — | — | — | 否 | 是 | nextval('dict_med_insur_serial_no_seq'::regclass) | — |
| 2 | `med_insur_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 3 | `med_insur_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `med_insur_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `pinyin` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `wubi` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `med_insur_category_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 8 | `med_insur_category_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `med_insur_category_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 10 | `med_insur_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `med_insur_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `med_insur_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `reconciliation_cycle_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `reconciliation_cycle_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `reconciliation_cycle_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `medicine_self_pay_ratio` | numeric(16,4) | — | 16 | 4 | 否 | 否 | — | — |
| 17 | `non_medicine_self_pay_ratio` | numeric(16,4) | — | 16 | 4 | 否 | 否 | — | — |
| 18 | `settlement_priority` | integer | — | — | — | 否 | 否 | — | — |
| 19 | `dual_channel_medicine_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 20 | `contract_required_flag` | character varying(9) | 9 | — | — | 否 | 否 | — | — |
| 21 | `stat_standard_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `stat_standard_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `source_serial_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 26 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 27 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 28 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 29 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 30 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 32 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 33 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 34 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 35 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；36 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
