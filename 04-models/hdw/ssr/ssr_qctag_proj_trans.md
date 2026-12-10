# ssr_qctag_proj_trans

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `ssr_qctag_proj_trans` |
| 对象类型 | TABLE |
| 表注释 | 科技成果转化合同事实表 |
| 字段数 | 24 |
| 主键 | `contract_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `contract_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `contract_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `project_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 4 | `contract_date` | date | — | — | — | 否 | 否 | — | — |
| 5 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `trans_amount` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 9 | `tech_conv_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 10 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 14 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 16 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 17 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 18 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 19 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 20 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 21 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 22 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 23 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；24 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
