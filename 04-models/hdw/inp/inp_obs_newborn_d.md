# inp_obs_newborn_d

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `inp_obs_newborn_d` |
| 对象类型 | TABLE |
| 表注释 | — |
| 字段数 | 30 |
| 主键 | `hosp_scope_soid`、`sys_soid`、`newborn_id` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 3 | `hospital_key` | numeric(19,0) | — | 19 | 0 | 否 | 是 | — | — |
| 4 | `hospital_no` | character varying(64) | 64 | — | — | 否 | 是 | — | — |
| 5 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 是 | — | — |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 是 | — | — |
| 7 | `sys_data_source` | character varying(64) | 64 | — | — | 否 | 是 | — | — |
| 8 | `is_del` | numeric(4,0) | — | 4 | 0 | 否 | 是 | — | — |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 是 | — | — |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 是 | — | — |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 是 | — | — |
| 12 | `newborn_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 13 | `person_id` | character varying(64) | 64 | — | — | 否 | 是 | — | — |
| 14 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 是 | — | — |
| 15 | `encounter_type_key` | numeric(19,0) | — | 19 | 0 | 否 | 是 | — | — |
| 16 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 是 | — | — |
| 17 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 是 | — | — |
| 18 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 是 | — | — |
| 19 | `delivery_id` | character varying(64) | 64 | — | — | 否 | 是 | — | — |
| 20 | `dept_key` | numeric(19,0) | — | 19 | 0 | 否 | 是 | — | — |
| 21 | `birth_at` | timestamp without time zone | — | — | — | 否 | 是 | — | — |
| 22 | `macrosomia_flag` | numeric(4,0) | — | 4 | 0 | 否 | 是 | — | — |
| 23 | `livebirth_flag` | numeric(4,0) | — | 4 | 0 | 否 | 是 | — | — |
| 24 | `macrosomia_cnt` | numeric(19,0) | — | 19 | 0 | 否 | 是 | — | — |
| 25 | `livebirth_cnt` | numeric(19,0) | — | 19 | 0 | 否 | 是 | — | — |
| 26 | `term_flag` | numeric(4,0) | — | 4 | 0 | 否 | 是 | — | — |
| 27 | `term_livebirth_flag` | numeric(4,0) | — | 4 | 0 | 否 | 是 | — | — |
| 28 | `term_livebirth_cnt` | numeric(19,0) | — | 19 | 0 | 否 | 是 | — | — |
| 29 | `term_apgar_low_flag` | numeric(4,0) | — | 4 | 0 | 否 | 是 | — | — |
| 30 | `term_apgar_low_cnt` | numeric(19,0) | — | 19 | 0 | 否 | 是 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；30 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
