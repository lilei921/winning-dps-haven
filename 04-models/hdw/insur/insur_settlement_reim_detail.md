# insur_settlement_reim_detail

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `insur_settlement_reim_detail` |
| 对象类型 | TABLE |
| 表注释 | 医保结算单 |
| 字段数 | 57 |
| 主键 | `setl_insur_reim_detail_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `setl_insur_reim_detail_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `med_insur_sign_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `insur_encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `settlement_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `settlement_direction_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `txn_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 13 | `insur_settlement_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `pre_settled_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 15 | `settled_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 16 | `settlement_insur_reim_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 17 | `third_party_txn_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `med_insti_insur_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `medical_insurance_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `seq_no` | integer | — | — | — | 否 | 否 | — | — |
| 21 | `med_insti_interface_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `settlement_source_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `settlement_direction_cpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `insur_settlement_status_cpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `settlement_source_cpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `reg_not_uploaded_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `insur_refunded_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `insur_uploaded_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `insur_per_acct_used_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `insur_per_acct_trans_amount` | numeric(16,6) | — | 16 | 6 | 否 | 否 | — | — |
| 31 | `force_insur_setl_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `insur_dept_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 33 | `insur_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 34 | `med_insur_partic_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `med_insur_partic_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `insurance_category_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `insurance_category_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `med_category_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `insurance_disease_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `insurance_disease_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `insurance_disease_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 42 | `insur_purse_used_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `insurance_company_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `insurance_company_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `insurance_policy_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 47 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 48 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 49 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 50 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 51 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 53 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 54 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 55 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 56 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；57 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
