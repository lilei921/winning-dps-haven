# pe_service

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `pe_service` |
| 对象类型 | TABLE |
| 表注释 | 体检服务 |
| 字段数 | 30 |
| 主键 | `ps_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `ps_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `ps_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `ps_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 4 | `ps_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `custom_group_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 6 | `charge_unit` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `unit_price` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 8 | `exec_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `exec_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 10 | `exec_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `discount_allowed_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 12 | `gender_limit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `pinyin` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `wubi` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `notes` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 16 | `memo` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 17 | `enabled_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `seq_no` | smallint | — | — | — | 否 | 否 | — | — |
| 19 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 20 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 21 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 22 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 23 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 24 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 26 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 27 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 28 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 29 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；30 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
