# outp_schedule_time_segment

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `outp_schedule_time_segment` |
| 对象类型 | TABLE |
| 表注释 | 门诊排班按时间段分配 |
| 字段数 | 22 |
| 主键 | `outp_sched_time_period_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `outp_sched_time_period_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `outp_sched_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `child_resource_pool_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `dst_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `seq_no` | smallint | — | — | — | 否 | 否 | — | — |
| 6 | `start_time` | character varying(10) | 10 | — | — | 否 | 否 | — | — |
| 7 | `end_time` | character varying(10) | 10 | — | — | 否 | 否 | — | — |
| 8 | `distribution_ratio` | smallint | — | — | — | 否 | 否 | — | — |
| 9 | `biz_initial_nos` | character varying(4000) | 4000 | — | — | 否 | 否 | — | — |
| 10 | `allocated_qty` | smallint | — | — | — | 否 | 否 | — | — |
| 11 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 12 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 13 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 14 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 15 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 16 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 18 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 19 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 20 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 21 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；22 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
