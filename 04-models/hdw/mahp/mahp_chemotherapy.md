# mahp_chemotherapy

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `mahp_chemotherapy` |
| 对象类型 | TABLE |
| 表注释 | 首页化疗记录 |
| 字段数 | 29 |
| 主键 | `mahp_chemotherapy_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `mahp_chemotherapy_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `mahp_chemotherapy_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `mahp_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `mahp_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 5 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `inpatient_count` | integer | — | — | — | 否 | 否 | — | — |
| 7 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `imrn` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `chemo_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 10 | `chemo_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 11 | `chemo_agent_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `chemo_course` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `chemo_effect_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `chemo_effect_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 15 | `chemo_effect_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `seq_no` | smallint | — | — | — | 否 | 否 | — | — |
| 17 | `mahp_list_uuid` | character varying(36) | 36 | — | — | 否 | 否 | — | — |
| 18 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 19 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 20 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 21 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 22 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 23 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 25 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 26 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 27 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 28 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；29 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
