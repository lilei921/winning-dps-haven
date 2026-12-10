# raod_sys_result_to_code

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `raod_sys_result_to_code` |
| 对象类型 | TABLE |
| 表注释 | 分析问题类型代码和三大类28小项关联表 |
| 字段数 | 15 |
| 主键 | `rslt_type_no`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `rslt_type_no` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `type3_item28_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `remark` | character varying(200) | 200 | — | — | 否 | 否 | — | — |
| 4 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 5 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 6 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 7 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 8 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 9 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 11 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 12 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 13 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 14 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；15 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
