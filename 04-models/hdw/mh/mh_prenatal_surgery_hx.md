# mh_prenatal_surgery_hx

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `mh_prenatal_surgery_hx` |
| 对象类型 | TABLE |
| 表注释 | 孕产妇产检-手术史 |
| 字段数 | 39 |
| 主键 | `renatal_surgery_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `renatal_surgery_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `renatal_surgery_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `prenatal_care_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `prenatal_care_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `pregnancy_document_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `healthcare_manual_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `uterine_surgery_sno` | smallint | — | — | — | 否 | 否 | — | — |
| 8 | `surg_hosp_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `surg_hosp_class` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 10 | `surg_hosp_other` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 11 | `surg_method_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 12 | `surg_method_other` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 13 | `surg_indicator_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 14 | `psh_uterine_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 15 | `psh_uterine_other` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 16 | `surgery_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `postpartum_hemorrhage_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 18 | `blood_transfusion_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 19 | `postpartum_infection_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 20 | `postpartum_infection_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 21 | `neonatal_weight1` | numeric(5,0) | — | 5 | 0 | 否 | 否 | — | — |
| 22 | `neonatal_weight2` | numeric(5,0) | — | 5 | 0 | 否 | 否 | — | — |
| 23 | `neonatal_weight3` | numeric(5,0) | — | 5 | 0 | 否 | 否 | — | — |
| 24 | `neonatal_weight4` | numeric(5,0) | — | 5 | 0 | 否 | 否 | — | — |
| 25 | `entry_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `entry_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `current_status` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 28 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 29 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 30 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 31 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 32 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 33 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 35 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 36 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 37 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 38 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；39 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
