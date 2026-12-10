# outp_bill

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `outp_bill` |
| 对象类型 | TABLE |
| 表注释 | 门诊账单 |
| 字段数 | 29 |
| 主键 | `bill_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `bill_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `bill_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `biz_role_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `bill_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `bill_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `bill_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `bill_type_display` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `bill_type_cpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `refundable_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 11 | `valid_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 12 | `manual_refund_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 13 | `created_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `create_employee_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `cancelled_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `cancel_employee_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `cancelled_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 18 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 19 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 20 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 21 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 22 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 23 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 25 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 26 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 27 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 28 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；29 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
