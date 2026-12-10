# hai_rpt_interface_adm

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `hai_rpt_interface_adm` |
| 对象类型 | TABLE |
| 表注释 | 院感统计接口表-在院患者(含当期出院) |
| 字段数 | 108 |
| 主键 | `hai_stat_time`、`order_no`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hai_stat_time` | character varying(8) | 8 | — | — | 是 | 是 | — | — |
| 2 | `order_no` | integer | — | — | — | 是 | 是 | — | — |
| 3 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `age` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 9 | `idcard_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `birth_date` | date | — | — | — | 否 | 否 | — | — |
| 11 | `addr_detail` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 12 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `imrn` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `inp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `inp_count` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `mahp_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `stat_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `stat_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 23 | `stat_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `current_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `current_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 26 | `current_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `admitted_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `admitted_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 29 | `admitted_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `admitted_area_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `admitted_area_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 32 | `admitted_area_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `admitted_bed` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 34 | `adm_disease_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `adm_disease_no` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 36 | `adm_disease_desc` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 37 | `admit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 38 | `house_physician_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `house_physician_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 40 | `house_physician_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `discharge_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 42 | `discharged_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `discharged_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 44 | `discharged_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `discharged_area_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `discharged_area_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 47 | `discharged_area_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `discharged_bed` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 49 | `inp_days` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 50 | `discharge_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `discharge_desc` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 52 | `transfer_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 53 | `newborn_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 54 | `miss_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 55 | `late_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 56 | `fill_main_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `fill_main_list` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 58 | `infect_rpt_case_qty` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 59 | `infect_now_case_qty` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 60 | `pat_infect_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 61 | `pat_infect_part_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 62 | `ast_submit_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 63 | `ast_used_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 64 | `ast_joint_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 65 | `ast_used_case_qty` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 66 | `drug_sens_result_no` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 67 | `bacteria_code_list` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 68 | `bacteria_name_list` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 69 | `resis_mechan_code` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 70 | `resis_mechan_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 71 | `bacteria_strains_qty` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 72 | `resis_strains_qty` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 73 | `resis_infect_case_qty` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 74 | `op1_inci_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 75 | `op1_inci_case_qty` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 76 | `op1_inci_infect_case_qty` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 77 | `op1_inci_ast_case_qty` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 78 | `cath_used_days` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 79 | `cath_infect_case_qty` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 80 | `bm_used_days` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 81 | `bm_infected_case_qty` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 82 | `venous_used_days` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 83 | `venous_infect_case_qty` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 84 | `fv_used_days` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 85 | `fv_infect_case_qty` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 86 | `scv_used_days` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 87 | `scv_infect_case_qty` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 88 | `ijv_used_days` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 89 | `ijv_infect_case_qty` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 90 | `picc_used_days` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 91 | `picc_infect_case_qty` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 92 | `port_used_days` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 93 | `port_infect_case_qty` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 94 | `uv_used_days` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 95 | `uv_infect_case_qty` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 96 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 97 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 98 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 99 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 100 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 101 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 102 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 103 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 104 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 105 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 106 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 107 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 108 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；108 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
