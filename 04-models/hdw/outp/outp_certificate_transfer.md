# outp_certificate_transfer

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `outp_certificate_transfer` |
| 对象类型 | TABLE |
| 表注释 | 门诊就诊单据-转诊单 |
| 字段数 | 21 |
| 主键 | `outp_cert_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `outp_cert_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `illness_summary` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 3 | `treatment_suggestion` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 4 | `init_diag_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 5 | `transfer_hospital` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 6 | `transfer_reason` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 7 | `problem` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 8 | `transfer_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 9 | `transfer_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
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
