# insur_bill_detail

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `insur_bill_detail` |
| 对象类型 | TABLE |
| 表注释 | 医保就诊的账单明细 |
| 字段数 | 38 |
| 主键 | `insur_outp_bill_detail_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `insur_outp_bill_detail_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `setl_insur_reim_detail_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `settlement_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `settlement_detail_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `recipe_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `commodity_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `commodity_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `inusr_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `inusr_item_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `commodity_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `commodity_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 18 | `commodity_quantity` | numeric(16,2) | — | 16 | 2 | 否 | 否 | — | — |
| 19 | `commodity_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 20 | `insur_self_afford_ratio` | numeric(5,4) | — | 5 | 4 | 否 | 否 | — | — |
| 21 | `self_pay_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 22 | `insur_over_limit_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 23 | `insur_brfore_self_pay_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 24 | `insur_direct_reim_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `community_discount_scale` | numeric(5,4) | — | 5 | 4 | 否 | 否 | — | — |
| 26 | `community_discount_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 27 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 28 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 29 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 30 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 31 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 32 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 34 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 35 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 36 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 37 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；38 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
