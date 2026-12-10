# uni_charge

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `uni_charge` |
| 对象类型 | TABLE |
| 表注释 | 收款 |
| 字段数 | 37 |
| 主键 | `charge_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `charge_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `charge_due_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 3 | `charge_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 4 | `charge_rounding_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 5 | `merger_charged_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 6 | `charge_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `charge_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `charge_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `charge_status_cpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `charge_source_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `charge_source_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `charge_source_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `charge_source_cpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `biz_source_ids` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 15 | `charged_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `charged_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `charged_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `txn_terminal_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `finished_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 20 | `charge_refund_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `charge_refund_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `charge_refund_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `first_charge_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `cancelled_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `source_hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 27 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 28 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 29 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 30 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 31 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 33 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 34 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 35 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 36 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；37 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
