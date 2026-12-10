# medtech_lis_qctag_rpt

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `medtech_lis_qctag_rpt` |
| 对象类型 | TABLE |
| 表注释 | 检验质量标签表_检验报告 |
| 字段数 | 98 |
| 主键 | `lis_qctag_rpt_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `lis_qctag_rpt_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `medtech_rpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `medtech_rpt_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `qt_work_group_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `qt_work_group_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `qt_work_group_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `test_cat_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `test_cat_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `test_cat_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 10 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `empi_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `baby_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 13 | `newborn_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `pat_prop_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `pat_prop_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `pat_prop_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `qt_pat_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `qt_pat_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `phone` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `contact_addr_detail` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 21 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `omrn` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `his_req_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `tech_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `sign_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 29 | `specimen_type_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `specimen_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `specimen_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 32 | `specimen_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `specimen_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `specimen_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 35 | `sample_desc_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `sample_desc_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `sample_desc_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 38 | `attendant_sign_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 39 | `group_sign_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 40 | `group_sec_sign_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 41 | `in_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 42 | `inst_group_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `inst_group_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `inst_group_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 45 | `inst_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `inst_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `inst_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 48 | `first_pub_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 49 | `publish_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 50 | `recovery_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `recovery_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 52 | `recovery_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `recovery_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 54 | `pub_recovery` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 55 | `recovery_content` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 56 | `his_charging_item_group_id` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 57 | `his_charging_item_group_no` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 58 | `his_charging_item_group_name` | character varying(4000) | 4000 | — | — | 否 | 否 | — | — |
| 59 | `charge_amount` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 60 | `auto_verify_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 61 | `abnormal_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 62 | `critical_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 63 | `incorrect_rpt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 64 | `correct_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 65 | `critical_need_circulate_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 66 | `critical_circulate_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 67 | `cv_report_ontime_item_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 68 | `urgent_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 69 | `cbc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 70 | `abg_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 71 | `e_exam_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 72 | `submi_t_rpt_45m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 73 | `blood_culture_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 74 | `biohazard_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 75 | `lab_dept_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 76 | `statistic_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 77 | `qt_print_access_status` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 78 | `serial_no` | integer | — | — | — | 否 | 否 | — | — |
| 79 | `ref_inst_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 80 | `test_inst_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 81 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 82 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 83 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 84 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 85 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 86 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 87 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 88 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 89 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 90 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 91 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 92 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 93 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 94 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 95 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 96 | `sampled_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 97 | `pre_analytic_tat_min` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 98 | `intra_analytic_tat_min` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；98 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
