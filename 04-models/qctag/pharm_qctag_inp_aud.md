# pharm_qctag_inp_aud

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `pharm_qctag_inp_aud` |
| 对象类型 | TABLE |
| 表注释 | — |
| 字段数 | 51 |
| 主键 | `cli_order_item_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `cli_order_item_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `cli_order_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `birth_date` | date | — | — | — | 否 | 否 | — | — |
| 10 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `prescribed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 14 | `recipe_doc_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `recipe_doc_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `recipe_doc_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `recipe_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `recipe_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 19 | `recipe_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `audit_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `audit_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `audit_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `audit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 24 | `stat_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 25 | `med_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `med_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `med_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 28 | `medicine_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `medicine_primary_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `medicine_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 31 | `pre_charge_audit_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `abx_prophy_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `abx_prophy_hours` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 34 | `infusion_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 39 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 41 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 42 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 43 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 44 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 45 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 47 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 48 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `piv_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `mod_piv_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；51 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
