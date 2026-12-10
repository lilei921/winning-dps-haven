# bi_rpt_qc_total_m

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `bi_rpt_qc_total_m` |
| 对象类型 | TABLE |
| 表注释 | BI质量汇总指标登记月报表 |
| 字段数 | 25 |
| 主键 | `hai_stat_time`、`qc_indicator_no`、`qc_indi_stat_no`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hai_stat_time` | character varying(8) | 8 | — | — | 是 | 是 | — | — |
| 2 | `bi_rpt_qc_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `qc_domain_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 4 | `qc_domain_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `qc_indicator_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `qc_indicator_no` | character varying(32) | 32 | — | — | 是 | 是 | — | — |
| 7 | `qc_indicator_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `qc_indi_stat_no` | character varying(32) | 32 | — | — | 是 | 是 | — | — |
| 9 | `qc_indi_stat_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `qc_indi_numerator` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 11 | `qc_indi_denominator` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 12 | `qc_indi_value` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 13 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 15 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 16 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 17 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 18 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 19 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 21 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 22 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 23 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 24 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；25 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
