# surg_schedule_ext

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `surg_schedule_ext` |
| 对象类型 | TABLE |
| 表注释 | — |
| 字段数 | 6 |
| 主键 | `surg_schedule_no`、`encounter_type_no`、`sys_soid`、`hospital_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `surg_schedule_no` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_type_no` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 3 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 4 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 5 | `anes_exec_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `surg_time_period_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；6 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
