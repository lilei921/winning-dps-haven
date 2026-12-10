# instr_income

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `instr_income` |
| 对象类型 | TABLE |
| 表注释 | 设备收入 |
| 字段数 | 44 |
| 主键 | `instr_income_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `instr_income_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `charge_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `charge_type_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 4 | `charge_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `accounting_period` | character varying(12) | 12 | — | — | 否 | 否 | — | — |
| 6 | `asset_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `asset_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `instr_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `card_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 10 | `charge_amount` | numeric(14,2) | — | 14 | 2 | 否 | 否 | — | — |
| 11 | `charge_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 12 | `refund_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 13 | `bill_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `bill_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `bill_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `charge_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `charge_item_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `charge_item_price` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 19 | `charge_item_unit` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 20 | `charge_set_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `charge_set_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `charge_set_price` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 23 | `charge_set_unit` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 24 | `exam_item_name` | character varying(128) | 128 | — | — | 否 | 否 | 127 | — |
| 25 | `charge_qty` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 26 | `rpt_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `rpt_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `rpt_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `exec_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `exec_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `exec_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 32 | `query_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 33 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 34 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 35 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 36 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 37 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 38 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 40 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 41 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 42 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 43 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；44 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
