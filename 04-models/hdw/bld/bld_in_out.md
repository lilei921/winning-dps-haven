# bld_in_out

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `bld_in_out` |
| 对象类型 | TABLE |
| 表注释 | 血袋出入库 |
| 字段数 | 192 |
| 主键 | `bld_in_out_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `bld_in_out_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `provide_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `component_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `component_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `component_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `donor_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `bld_breed_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `bld_breed_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `bld_breed_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 10 | `abo_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `abo_bld_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `abo_bld_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `abo_bld_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 14 | `rh_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `rhd_bld_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `rhd_bld_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `rhd_bld_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `rhe_bld_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `rhe_bld_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `rhe_bld_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `rhc_bld_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `rhc_bld_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `rhc_bld_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `blood_amount` | numeric(9,0) | — | 9 | 0 | 否 | 否 | — | — |
| 25 | `sum_price` | numeric(15,4) | — | 15 | 4 | 否 | 否 | — | — |
| 26 | `collect_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 27 | `expire_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 28 | `in_out_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `in_doctor_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `in_doctor_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `in_doctor_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 32 | `in_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 33 | `out_doctor_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `out_doctor_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `out_doctor_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 36 | `out_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 37 | `out_reason_desc` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 38 | `donor_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `bld_bag_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `bld_bag_process_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `bld_bag_process_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `bld_bag_process_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `bld_bag_process_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 44 | `bld_bag_process_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 45 | `confirm_doctor_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `confirm_doctor_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `confirm_doctor_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 48 | `in_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `in_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `in_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 51 | `in_reason_desc` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `out_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `out_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `out_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 55 | `verify_abo_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `verify_abo_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `verify_rh_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 58 | `verify_rh_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `comment` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 60 | `audit_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 61 | `audit_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 62 | `audit_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 63 | `audit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 64 | `audit_doctor_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 65 | `audit_doctor_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 66 | `audit_doctor_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 67 | `audit_comment_desc` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 68 | `audit_apply_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 69 | `audit_apply_doctor_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 70 | `audit_apply_doctor_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 71 | `audit_apply_doctor_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 72 | `bleach_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 73 | `radiate_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 74 | `inactiviate_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 75 | `store_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 76 | `store_order_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 77 | `pre_store_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 78 | `pre_store_order` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 79 | `confirm_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 80 | `self_blood_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 81 | `blood_take_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 82 | `blood_take_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 83 | `blood_take_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 84 | `exterior` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 85 | `package` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 86 | `transport_condition` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 87 | `label` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 88 | `blood_send_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 89 | `blood_send_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 90 | `blood_send_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 91 | `store_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 92 | `store_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 93 | `store_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 94 | `store_place` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 95 | `destroy_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 96 | `destroy_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 97 | `destroy_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 98 | `destroy_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 99 | `fail_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 100 | `restore_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 101 | `restore_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 102 | `restore_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 103 | `self_blood_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 104 | `restore_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 105 | `restore_reason_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 106 | `bag_process_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 107 | `bag_return_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 108 | `bag_return_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 109 | `bag_return_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 110 | `bag_return_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 111 | `bag_process_batch_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 112 | `accept_destroy_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 113 | `accept_destroy_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 114 | `accept_destroy_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 115 | `accept_destroy_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 116 | `donor_sex` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 117 | `donor_sex_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 118 | `donor_sex_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 119 | `donor_sex_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 120 | `donor_age` | smallint | — | — | — | 否 | 否 | — | — |
| 121 | `donate_count` | smallint | — | — | — | 否 | 否 | — | — |
| 122 | `in_price` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 123 | `out_price` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 124 | `blood_bag_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 125 | `invoice_batch_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 126 | `blood_bag_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 127 | `blood_station_out_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 128 | `blood_station_out_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 129 | `rhe_type_result` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 130 | `rhc_type_result` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 131 | `bag_not_clear_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 132 | `operator_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 133 | `operator_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 134 | `operator_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 135 | `operate_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 136 | `operate_pc_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 137 | `lis_in_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 138 | `prepare_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 139 | `take_user_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 140 | `take_user_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 141 | `take_user_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 142 | `take_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 143 | `label_print_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 144 | `label_print_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 145 | `label_print_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 146 | `label_print_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 147 | `label_print_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 148 | `source_verify_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 149 | `source_verify_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 150 | `source_verify_doc_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 151 | `source_verify_doc_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 152 | `source_abo_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 153 | `source_abo_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 154 | `source_rhd_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 155 | `source_rhd_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 156 | `source_oppo_abo_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 157 | `source_oppo_abo_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 158 | `source_rhe_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 159 | `source_rhe_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 160 | `source_rhle_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 161 | `source_rhle_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 162 | `source_rhc_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 163 | `source_rhc_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 164 | `source_rhlc_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 165 | `source_rhlc_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 166 | `rhle_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 167 | `rhle_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 168 | `rhlc_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 169 | `rhlc_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 170 | `rh_pheno_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 171 | `rh_pheno_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 172 | `bld_dept_process_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 173 | `bld_dept_process_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 174 | `bld_dept_process_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 175 | `bld_dept_process_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 176 | `serum_anti_body_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 177 | `serum_anti_body_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 178 | `serum_anti_body_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 179 | `hospital_area_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 180 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 181 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 182 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 183 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 184 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 185 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 186 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 187 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 188 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 189 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 190 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 191 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 192 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；192 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
