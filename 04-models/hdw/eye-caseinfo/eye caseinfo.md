# eye caseinfo

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `eye caseinfo` |
| 对象类型 | TABLE |
| 表注释 | — |
| 字段数 | 8 |
| 主键 | `caseid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `caseid` | integer | — | — | — | 是 | 是 | — | — |
| 2 | `rsc case` | character varying(255) | 255 | — | — | 否 | 否 | — | — |
| 3 | `oph case` | character varying(255) | 255 | — | — | 否 | 否 | — | — |
| 4 | `op time start` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 5 | `referral doctorid` | integer | — | — | — | 否 | 否 | — | — |
| 6 | `lake_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | now() | 数据进入时间 |
| 7 | `lake_del_flag` | integer | — | — | — | 否 | 否 | 0 | 数据删除标记(0-未删除,1-已删除) |
| 8 | `source_table_created_at` | character varying(255) | 255 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；8 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
