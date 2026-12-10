# nsqi_st_nsqds_s05_day

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `nsqi_st_nsqds_s05_day` |
| 对象类型 | TABLE |
| 表注释 | — |
| 字段数 | 10 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_code` | character varying(32) | 32 | — | — | 否 | 是 | — | — |
| 2 | `dept_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 3 | `ward_code` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 4 | `time_type` | character varying(8) | 8 | — | — | 否 | 是 | — | — |
| 5 | `date_time` | timestamp without time zone | — | — | — | 否 | 是 | — | — |
| 6 | `day_value` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 7 | `input_time` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 8 | `last_update_time` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 9 | `report_unit_code` | character varying(32) | 32 | — | — | 否 | 是 | — | — |
| 10 | `is_input` | character(1) | 1 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；10 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
