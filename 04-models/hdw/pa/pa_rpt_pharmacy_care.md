# pa_rpt_pharmacy_care

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `pa_rpt_pharmacy_care` |
| 对象类型 | TABLE |
| 表注释 | 住院患者药学监护统计表 |
| 字段数 | 56 |
| 主键 | `encounter_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `encounter_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `hospitalization_times` | smallint | — | — | — | 否 | 否 | — | — |
| 3 | `inpat_enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `mahp_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 5 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `identity_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `identity_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `identity_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `admitted_date` | date | — | — | — | 否 | 否 | — | — |
| 13 | `admitted_time` | character varying(10) | 10 | — | — | 否 | 否 | — | — |
| 14 | `admitted_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 15 | `admitted_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `admitted_area_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 17 | `admitted_area_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `discharged_date` | date | — | — | — | 否 | 否 | — | — |
| 19 | `discharged_time` | character varying(10) | 10 | — | — | 否 | 否 | — | — |
| 20 | `discharged_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 21 | `discharged_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `discharged_area_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 23 | `discharged_area_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `director_physician_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 25 | `director_physician_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `incharge_physician_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 27 | `incharge_physician_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `house_physician_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 29 | `house_physician_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `antibact_treat_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `submit_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `surgery_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `planned_reoperation_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `unplanned_reoperation_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `surgery_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `surgery_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `surgical_incision_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `surgical_incision_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `has_before_agent_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `has_after_agent_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `infusion_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `inp_total_amount` | numeric(14,4) | — | 14 | 4 | 否 | 否 | — | — |
| 43 | `inp_wstrn_med_amount` | numeric(14,4) | — | 14 | 4 | 否 | 否 | — | — |
| 44 | `pharmacy_care_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 46 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 47 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 48 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 49 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 50 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 52 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 53 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 54 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 55 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；56 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
